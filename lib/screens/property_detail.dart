import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PropertyDetailScreen extends StatefulWidget {
  final Map property;

  const PropertyDetailScreen({super.key, required this.property});

  @override
  State<PropertyDetailScreen> createState() => _PropertyDetailScreenState();
}

class _PropertyDetailScreenState extends State<PropertyDetailScreen> {
  int currentBid = 0;
  bool auctionEnded = false;
  bool auctionStarted = false;
  String winnerName = "Auto-Bidder";
  String winnerTime = "";
  int timeLeft = 25;
  bool isSold = false;


  Timer? countdownTimer;
  Timer? autoBidTimer;

  final TextEditingController bidController = TextEditingController();
  String bidResult = "";

  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;

  int userBid = 0; // track user bid separately

  @override
  void initState() {
    super.initState();
    currentBid = widget.property['currentBid'] ?? 0;
      checkIfPropertySold();

  }

  bool get isOwner => widget.property['sellerId'] == currentUserId;

Future<void> checkIfPropertySold() async {
  final snapshot = await FirebaseFirestore.instance
      .collection('bids')
      .where('property_id', isEqualTo: widget.property['id'])
      .limit(1)
      .get();

  if (snapshot.docs.isNotEmpty) {
    setState(() {
      isSold = true;
      auctionEnded = true;
      auctionStarted = false;
    });
  }
}
  void startAuction() {
    if (auctionStarted) return;

    setState(() {
      auctionStarted = true;
      auctionEnded = false;
      winnerName = "Auto-Bidder";
      timeLeft = 25;
    });
    

    // Countdown timer
    countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (timeLeft <= 0) {
        timer.cancel();
        if (!auctionEnded) endAuction();
      } else {
        setState(() => timeLeft--);
      }
    });

    // Auto-bid timer (UI only)
    autoBidTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!auctionEnded) placeAutoBid();
    });
  }

  void placeAutoBid() {
    int increment = 1000 + DateTime.now().millisecond % 1000;
    setState(() {
      currentBid += increment;
      winnerName = "Auto-Bidder";
    });
  }

  Future<void> placeBid(int bidAmount) async {
    if (isOwner) {
      setState(() => bidResult = "You cannot bid on your own property");
      return;
    }

    if (!auctionStarted) startAuction();

    if (bidAmount <= currentBid) {
      setState(() => bidResult = "Your bid must be higher!");
      return;
    }

    setState(() {
      currentBid = bidAmount;
      winnerName = "You";
      userBid = bidAmount; // track user bid
      bidResult = "Bid placed successfully!";
    });

    bidController.clear();
  }

  Future<void> endAuction() async {
    if (auctionEnded) return;

    setState(() => auctionEnded = true);
    autoBidTimer?.cancel();
    countdownTimer?.cancel();

    final bidsRef = FirebaseFirestore.instance.collection('bids');

    // Determine winner
    bool userWon = winnerName == "You";

    if (userBid > 0) {
      // Store the user's bid result
      await bidsRef.add({
        'property_id': widget.property['id'],
        'user_id': currentUserId,
        'bid_amount': userBid,
        'bid_time': FieldValue.serverTimestamp(),
        'is_winner': userWon ? 1 : 0,
      });
    }

    setState(() {
      winnerTime = DateTime.now().toLocal().toString();
    });
  }

  @override
  void dispose() {
    countdownTimer?.cancel();
    autoBidTimer?.cancel();
    bidController.dispose();
    super.dispose();
  }

  void showBidModal() {
    if (isOwner) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You cannot bid on your own property")),
      );
      return;
    }
    if (isSold) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Sorry, this property is already sold"),
        backgroundColor: Colors.red,
      ),
    );
    return;
  }


    if (auctionEnded) return;

    Timer? dialogTimer;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            dialogTimer ??= Timer.periodic(const Duration(seconds: 1), (_) {
              if (auctionEnded) dialogTimer?.cancel();
              else setModalState(() {});
            });

            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text("Place Your Bid",
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: auctionEnded
                                ? Colors.red
                                : auctionStarted
                                    ? Colors.orange
                                    : Colors.green,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            auctionEnded
                                ? "Ended"
                                : auctionStarted
                                    ? "Live"
                                    : "Not Started",
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ),
                        if (auctionStarted && !auctionEnded)
                          Row(
                            children: [
                              const Icon(Icons.timer, size: 18, color: Colors.red),
                              const SizedBox(width: 4),
                              Text("$timeLeft s",
                                  style: const TextStyle(
                                      fontSize: 14, fontWeight: FontWeight.bold)),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text("Current Bid", style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                    const SizedBox(height: 4),
                    Text("\$${currentBid}",
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1e5fff))),
                    const SizedBox(height: 16),
                    TextField(
                      controller: bidController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        prefixText: "\$ ",
                        hintText: "Enter higher amount",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (bidResult.isNotEmpty)
                      Text(bidResult,
                          style: TextStyle(
                              color: bidResult.contains("success") ? Colors.green : Colors.red)),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        int bidAmount = int.tryParse(bidController.text) ?? 0;
                        placeBid(bidAmount);
                        setModalState(() {});
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1e5fff),
                        minimumSize: const Size.fromHeight(44),
                      ),
                      child: const Text("Submit Bid"),
                    ),
                    TextButton(
                      onPressed: () {
                        dialogTimer?.cancel();
                        Navigator.pop(context);
                        bidController.clear();
                        bidResult = "";
                      },
                      child: const Text("Cancel"),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).then((_) {
      dialogTimer?.cancel();
    });
  }

  Widget buildPropertyImage() {
    if (widget.property['images'] != null &&
        (widget.property['images'] as List).isNotEmpty) {
      final imagePath = widget.property['images'][0];
      if (imagePath.startsWith("http")) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(imagePath,
              fit: BoxFit.cover, width: double.infinity, height: 250),
        );
      } else {
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(File(imagePath),
              fit: BoxFit.cover, width: double.infinity, height: 250),
        );
      }
    }
    return Container(
      height: 250,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(child: Icon(Icons.home, size: 40)),
    );
  }

  Widget buildAuctionCard() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: auctionEnded ? Colors.blueGrey[50] : Colors.blue[50],
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Current Bid", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: winnerName == "You" ? Colors.green : Colors.orange,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text("\$ $currentBid",
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.timer, size: 20, color: Colors.grey),
              const SizedBox(width: 4),
              Text(
                auctionEnded
                    ? "Auction Ended"
                    : auctionStarted
                        ? "$timeLeft s remaining"
                        : "Auction Not Started",
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: (auctionStarted && timeLeft <= 5) ? Colors.red : Colors.black87),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (auctionStarted && !auctionEnded)
            Text("Last bid by: $winnerName",
                style: TextStyle(
                    fontSize: 14,
                    color: winnerName == "You" ? Colors.green[800] : Colors.orange[800])),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isOwner ? null : showBidModal,
              style: ElevatedButton.styleFrom(
                backgroundColor: isOwner ? Colors.grey : const Color(0xFF1e5fff),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(isOwner ? "You own this property" : "Place Bid",
                  style: const TextStyle(fontSize: 16)),
            ),
          ),
          const SizedBox(height: 16),
          if (auctionEnded)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Auction Winner",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text("Winner: ${winnerName == "You" ? "You" : "Auto-bidder Winner"}",
                      style: const TextStyle(fontSize: 14)),
                  Text("Final Price: \$ $currentBid", style: const TextStyle(fontSize: 14)),
                  Text("Time: $winnerTime", style: const TextStyle(fontSize: 14)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget buildInfoCard(String label, String value, {IconData? icon}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Column(
          children: [
            if (icon != null) Icon(icon, size: 24, color: Colors.blue),
            Text(value,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.property['title'] ?? "Property"),
        backgroundColor: const Color(0xFF3f7fd1),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildPropertyImage(),
            const SizedBox(height: 16),
            Text(widget.property['title'] ?? "No Title",
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(widget.property['type'] ?? "N/A",
                style: TextStyle(fontSize: 16, color: Colors.grey[700])),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.location_on, size: 18, color: Colors.grey),
                const SizedBox(width: 4),
                Text(widget.property['location'] ?? "N/A",
                    style: TextStyle(fontSize: 14, color: Colors.grey[700])),
              ],
            ),
            const SizedBox(height: 16),
            buildAuctionCard(),
            const SizedBox(height: 20),
            Text("Description",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(widget.property['description'] ?? "No description available.",
                style: const TextStyle(fontSize: 14, color: Colors.black87)),
            const SizedBox(height: 20),
            Row(
              children: [
                buildInfoCard("Bedrooms", widget.property['bedrooms']?.toString() ?? "0",
                    icon: Icons.bed),
                buildInfoCard("Bathrooms", widget.property['bathrooms']?.toString() ?? "0",
                    icon: Icons.bathroom),
                buildInfoCard("Area",
                    (widget.property['area']?.toString() ?? "0") + " sq ft",
                    icon: Icons.square_foot),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
