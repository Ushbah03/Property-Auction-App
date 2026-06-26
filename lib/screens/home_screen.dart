import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:semester_project/screens/side_menu.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> properties = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadProperties();
  }
Future<void> loadProperties() async {
    try {
      final snapshot =
          await FirebaseFirestore.instance.collection("auctions").get();
      final data = snapshot.docs.map((doc) {
        final d = doc.data();
        d['id'] = doc.id; // store document id if needed later
        return d;
      }).toList();

      setState(() {
        properties = List<Map<String, dynamic>>.from(data);
        isLoading = false;
      });
    } catch (e) {
      print("Error fetching auctions: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      title: "AuctionHub",
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF3f7fd1),
              Color(0xFFb8d4ff),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  const SizedBox(height: 60),

                  /// HERO SECTION
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF3f7fd1), Colors.white],
                        ),
                      ),
                      child: const Column(
                        children: [
                          Text(
                            "Find Your Dream House",
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1a2a45),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 12),
                          Text(
                            "2000+ auctions scheduled | 1000+ auctions completed",
                            style: TextStyle(
                              fontSize: 16,
                              color: Color(0xFF2d4b73),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  /// PROPERTY GRID
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: GridView.builder(
                        itemCount: properties.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.75,
                        ),
                        itemBuilder: (context, index) {
                          final prop = properties[index];

                          // Get first image; fallback if missing
                          Widget imageWidget;
                          if (prop['images'] != null &&
                              (prop['images'] as List).isNotEmpty) {
                            final imagePath = prop['images'][0];

                            if (imagePath.startsWith("http")) {
                              // If somehow a URL
                              imageWidget = Image.network(
                                imagePath,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              );
                            } else {
                              // Local file path
                              imageWidget = Image.file(
                                File(imagePath),
                                width: double.infinity,
                                fit: BoxFit.cover,
                              );
                            }
                          } else {
                            // Placeholder
                            imageWidget = Container(
                              color: Colors.grey[300],
                              child: const Center(
                                child: Icon(Icons.home, size: 40),
                              ),
                            );
                          }

                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 6,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                /// IMAGE
                                Expanded(
                                  child: Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: const BorderRadius.vertical(
                                            top: Radius.circular(12)),
                                        child: imageWidget,
                                      ),
                                      if (prop['endDate'] != null)
                                        Positioned(
                                          top: 8,
                                          left: 8,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 6, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: Colors.green,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              getTimeLeft(prop['endDate']),
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),

                                /// TEXT SECTION
                                Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        prop['title'] ?? "No Title",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        prop['location'] ?? "No Location",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF4a6a8c)),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        "\$${prop['currentBid'] ?? 0}",
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF1e5fff)),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
      ),
    );
  }

  /// Helper: calculate time left from Firestore Timestamp
  String getTimeLeft(dynamic endDate) {
    DateTime end;
    if (endDate is Timestamp) {
      end = endDate.toDate();
    } else if (endDate is DateTime) {
      end = endDate;
    } else {
      return "";
    }

    final diff = end.difference(DateTime.now());
    if (diff.isNegative) return "Ended";
    if (diff.inDays > 0) return "${diff.inDays}d left";
    if (diff.inHours > 0) return "${diff.inHours}h left";
    if (diff.inMinutes > 0) return "${diff.inMinutes}m left";
    return "Less than 1m";
  }
}
