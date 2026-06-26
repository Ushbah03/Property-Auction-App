import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:semester_project/screens/property_detail.dart';
import 'package:semester_project/screens/side_menu.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}
class _CatalogScreenState extends State<CatalogScreen> {
  List<Map<String, dynamic>> properties = [];
  List<Map<String, dynamic>> filteredProperties = [];
  String? selectedType;
  bool isLoading = true;

  //  Fixed property types
  final List<String> propertyTypes = ["House", "Apartment", "Villa", "Mansion"];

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
        d['id'] = doc.id;
        return d;
      }).toList();

      setState(() {
        properties = List<Map<String, dynamic>>.from(data);
        filteredProperties = List.from(properties);
        isLoading = false;
      });
    } catch (e) {
      print("Error fetching auctions: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  void filterByType(String? type) {
    setState(() {
      selectedType = type;
      if (type == null || type == "All") {
        filteredProperties = List.from(properties);
      } else {
        filteredProperties =
            properties.where((prop) => prop['type'] == type).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final types = ["All"] + propertyTypes;

    return MainLayout(
      title: "Catalog",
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
                  const SizedBox(height: 20),

                  // FILTER + HERO SECTION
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
                      child: Column(
                        children: [
                          // FILTER DROPDOWN
                          DropdownButton<String>(
                            value: selectedType ?? "All",
                            items: types
                                .map((t) => DropdownMenuItem(
                                      value: t,
                                      child: Text(t),
                                    ))
                                .toList(),
                            onChanged: filterByType,
                            isExpanded: true,
                            underline: Container(),
                          ),
                          const SizedBox(height: 16),

                          // HERO TEXT
                          const Center(
                            child: Text(
                              "Find Your Dream Space",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontSize: 26),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // PROPERTIES GRID
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: GridView.builder(
                        itemCount: filteredProperties.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 0.75,
                        ),
                        itemBuilder: (context, index) {
                          final prop = filteredProperties[index];

                          // IMAGE WIDGET (cloud URL or local file)
                          Widget imageWidget;
                          if (prop['images'] != null &&
                              (prop['images'] as List).isNotEmpty) {
                            final imagePath = prop['images'][0];
                            if (imagePath.startsWith("http")) {
                              imageWidget = Image.network(
                                imagePath,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              );
                            } else {
                              imageWidget = Image.file(
                                File(imagePath),
                                width: double.infinity,
                                fit: BoxFit.cover,
                              );
                            }
                          } else {
                            imageWidget = Container(
                              color: Colors.grey[300],
                              child: const Center(
                                child: Icon(Icons.home, size: 40),
                              ),
                            );
                          }

                          return GestureDetector(
                            onTap: () {
                              // Navigate to PropertyDetailScreen with Firebase/local data
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      PropertyDetailScreen(property: prop),
                                ),
                              );
                            },
                            child: Container(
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
                                  // IMAGE
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(12),
                                        topRight: Radius.circular(12),
                                      ),
                                      child: imageWidget,
                                    ),
                                  ),
                                  // TEXT
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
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
                                        const SizedBox(height: 4),
                                        Text(
                                          prop['type'] ?? "",
                                          style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey[600]),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
