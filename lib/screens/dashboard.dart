import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:semester_project/screens/side_menu.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;

  /// USER INFO
  String userName = "";
  String userPhone = "";
  String userEmail = "";

  /// STATS
  int totalBids = 0;
  int wonAuctions = 0;
  int lostAuctions = 0;
  int activeBids = 0;

  /// DATA
  List<Map<String, dynamic>> recentActivity = [];
  List<Map<String, dynamic>> listedProperties = [];

  @override
  void initState() {
    super.initState();
    fetchDashboardData();
  }

  Future<void> fetchDashboardData() async {
    final firestore = FirebaseFirestore.instance;
    final usersRef = firestore.collection('users');
    final bidsRef = firestore.collection('bids');
    final auctionsRef = firestore.collection('auctions');

    /// 🔹 USER INFO
    final userDoc = await usersRef.doc(currentUserId).get();
    if (userDoc.exists) {
      final data = userDoc.data()!;
      userName = data['fullName'] ?? '';
      userPhone = data['phone'] ?? '';
      userEmail = data['email'] ?? '';
    }

    ///  USER BIDS
    final userBidsSnapshot =
        await bidsRef.where('user_id', isEqualTo: currentUserId).get();

    totalBids = userBidsSnapshot.docs.length;
    wonAuctions =
        userBidsSnapshot.docs.where((d) => d['is_winner'] == 1).length;
    lostAuctions =
        userBidsSnapshot.docs.where((d) => d['is_winner'] == 0).length;
    activeBids =
        userBidsSnapshot.docs.where((d) => d['is_winner'] == null).length;

    ///  RECENT ACTIVITY
    recentActivity = await Future.wait(
      userBidsSnapshot.docs.map((doc) async {
        String propertyTitle = "Unknown Property";

        final auctionSnap =
            await auctionsRef.doc(doc['property_id']).get();

        if (auctionSnap.exists) {
          propertyTitle = auctionSnap['title'] ?? "Untitled";
        }

        return {
          "property": propertyTitle,
          "bid": "\$${doc['bid_amount']}",
          "status": doc['is_winner'] == 1
              ? "Won"
              : doc['is_winner'] == 0
                  ? "Lost"
                  : "Pending",
          "date": (doc['bid_time'] as Timestamp)
              .toDate()
              .toLocal()
              .toString()
              .split(" ")[0],
        };
      }),
    );

    ///  MY LISTED PROPERTIES
    final listedSnapshot =
        await auctionsRef.where('sellerId', isEqualTo: currentUserId).get();

    listedProperties = listedSnapshot.docs
        .map((doc) => {
              "id": doc.id,
              "title": doc['title'],
            })
        .toList();

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      title: "Dashboard",
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF3f7fd1), Color(0xFFb8d4ff)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// 🔹 PROFILE CARD
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 4,
                color: const Color(0xFFE9F2FF),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Your Dashboard",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F4FA3),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text("Name: $userName"),
                      Text("Phone: $userPhone"),
                      Text("Email: $userEmail"),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              /// 🔹 SUMMARY CARDS (OVERFLOW FIXED)
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 4,
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  mainAxisExtent: 80, //  FIXED HEIGHT
                ),
                itemBuilder: (context, index) {
                  final items = [
                    {"title": "Total Bids", "value": totalBids},
                    {"title": "Won Auctions", "value": wonAuctions},
                    {"title": "Lost Auctions", "value": lostAuctions},
                    {"title": "Active Bids", "value": activeBids},
                  ];

                  return buildSummaryCard(
                    items[index]['title'] as String,
                    items[index]['value'] as int,
                  );
                },
              ),

              const SizedBox(height: 24),

              /// 🔹 MY LISTED PROPERTIES
              const Text(
                "My Listed Properties",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F4FA3),
                ),
              ),
              const SizedBox(height: 12),
              if (listedProperties.isEmpty)
                const Text("No properties listed"),
              ...listedProperties.map(
                (prop) => Card(
                  child: ListTile(
                    title: Text(prop['title']),
                    trailing:
                        const Icon(Icons.arrow_forward_ios, size: 16),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              /// 🔹 RECENT ACTIVITY
              const Text(
                "Recent Activity",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F4FA3),
                ),
              ),
              const SizedBox(height: 12),

              Card(
                elevation: 3,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columnSpacing: 24,
                    headingRowColor:
                        MaterialStateProperty.all(Color(0xFF1F4FA3)),
                    headingTextStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    columns: const [
                      DataColumn(label: Text("Property")),
                      DataColumn(label: Text("Your Bid")),
                      DataColumn(label: Text("Status")),
                      DataColumn(label: Text("Date")),
                    ],
                    rows: recentActivity.map((activity) {
                      return DataRow(cells: [
                        DataCell(
                          SizedBox(
                            width: 140,
                            child: Text(
                              activity['property'],
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        DataCell(Text(activity['bid'])),
                        DataCell(
                          Text(
                            activity['status'],
                            style: TextStyle(
                              color: activity['status'] == "Won"
                                  ? Colors.green
                                  : activity['status'] == "Lost"
                                      ? Colors.red
                                      : Colors.orange,
                            ),
                          ),
                        ),
                        DataCell(Text(activity['date'])),
                      ]);
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 🔹 SUMMARY CARD WIDGET
  Widget buildSummaryCard(String title, int value) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      elevation: 3,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value.toString(),
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F4FA3),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF4A6A8C),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
