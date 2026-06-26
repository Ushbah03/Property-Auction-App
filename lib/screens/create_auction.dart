import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:semester_project/screens/side_menu.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class CreateAuctionScreen extends StatefulWidget {
  const CreateAuctionScreen({super.key});

  @override
  _CreateAuctionScreenState createState() => _CreateAuctionScreenState();
}

class _CreateAuctionScreenState extends State<CreateAuctionScreen> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController areaController = TextEditingController();
  final TextEditingController builtYearController = TextEditingController();
  final TextEditingController locationController = TextEditingController();

  String? selectedBedrooms;
  String? selectedBathrooms;
  String? selectedParking;
  String? selectedGarden;
  String? selectedType;

  DateTime? endDate;
  File? selectedImage;
  final ImagePicker _picker = ImagePicker();

  final List<String> bedroomsOptions = ["1", "2", "3", "4"];
  final List<String> bathroomsOptions = ["1", "2", "3", "4"];
  final List<String> yesNoOptions = ["Yes", "No"];
  final List<String> propertyTypes = ["House", "Apartment", "Villa", "Mansion"];

  // ✅ PICK IMAGE + SAVE LOCALLY
  Future<void> pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    final directory = await getApplicationDocumentsDirectory();
    final fileName = path.basename(image.path);

    final savedImage =
        await File(image.path).copy('${directory.path}/$fileName');

    setState(() {
      selectedImage = savedImage;
    });
  }

  // ✅ CREATE AUCTION
  Future<void> createAuction() async {
    if (titleController.text.isEmpty ||
        descController.text.isEmpty ||
        priceController.text.isEmpty ||
        selectedType == null ||
        areaController.text.isEmpty ||
        builtYearController.text.isEmpty ||
        locationController.text.isEmpty ||
        selectedImage == null ||
        endDate == null ||
        selectedBedrooms == null ||
        selectedBathrooms == null ||
        selectedParking == null ||
        selectedGarden == null) {
      showSnackBar("Please fill all fields", isError: true);
      return;
    }

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final auctionData = {
        "title": titleController.text,
        "description": descController.text,
        "currentBid": int.parse(priceController.text),
        "type": selectedType,
        "bedrooms": int.parse(selectedBedrooms!),
        "bathrooms": int.parse(selectedBathrooms!),
        "area": areaController.text,
        "builtYear": int.parse(builtYearController.text),
        "parking": selectedParking,
        "garden": selectedGarden,
        "location": locationController.text,
        "endDate": Timestamp.fromDate(endDate!),
        "images": [selectedImage!.path], // local path
        "sellerId": user.uid,
        "sellerEmail": user.email,
        "createdAt": FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance
          .collection("auctions")
          .add(auctionData);

      showSnackBar("Auction created successfully");

      // ✅ Navigate to CatalogScreen
      Navigator.pushReplacementNamed(context, '/catalog');
      
    } catch (e) {
      showSnackBar("Error: ${e.toString()}", isError: true);
    }
  }

  // ✅ Helper function for colored SnackBars
  void showSnackBar(String message, {bool isError = false}) {
    final snackBar = SnackBar(
      content: Row(
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.check_circle_outline,
            color: Colors.white,
          ),
          SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      ),
      backgroundColor: isError ? Colors.red : Colors.green,
      behavior: SnackBarBehavior.floating,
      margin: EdgeInsets.all(16),
      duration: Duration(seconds: 3),
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Color(0xFF1E88E5);
    final lightBlue = Color.fromARGB(255, 190, 213, 229);

    return MainLayout(
      title: "Create Auction",
      child: SingleChildScrollView(
        padding: EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: pickImage,
              child: Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: lightBlue,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: primaryColor, width: 1.5),
                ),
                child: selectedImage == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt,
                              size: 35, color: primaryColor),
                          SizedBox(height: 8),
                          Text("Upload Property Image",
                              style: TextStyle(color: primaryColor)),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(selectedImage!,
                            fit: BoxFit.cover, width: double.infinity),
                      ),
              ),
            ),

            SizedBox(height: 25),

            buildTextField("Title", titleController),
            buildTextField("Description", descController, maxLines: 4),
            buildTextField("Starting Price (USD)", priceController,
                keyboard: TextInputType.number),
            
            // ✅ Property Type Dropdown
            buildDropdown(
              "Property Type",
              selectedType,
              propertyTypes,
              (v) => setState(() => selectedType = v),
            ),

            buildTextField("Area (sq ft)", areaController),
            buildTextField("Built Year", builtYearController,
                keyboard: TextInputType.number),
            buildTextField("Location", locationController),

            buildDropdown("Bedrooms", selectedBedrooms, bedroomsOptions,
                (v) => setState(() => selectedBedrooms = v)),
            buildDropdown("Bathrooms", selectedBathrooms, bathroomsOptions,
                (v) => setState(() => selectedBathrooms = v)),
            buildDropdown("Parking", selectedParking, yesNoOptions,
                (v) => setState(() => selectedParking = v)),
            buildDropdown("Garden", selectedGarden, yesNoOptions,
                (v) => setState(() => selectedGarden = v)),

            SizedBox(height: 20),

            InkWell(
              onTap: () async {
                DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now().add(Duration(days: 1)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2050),
                );
                if (picked != null) setState(() => endDate = picked);
              },
              child: Container(
                padding: EdgeInsets.all(14),
                decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(5)),
                child: Text(endDate == null
                    ? "Select End Date"
                    : "${endDate!.day}/${endDate!.month}/${endDate!.year}"),
              ),
            ),

            SizedBox(height: 35),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: createAuction,
                child: Text("Create Auction"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildTextField(String label, TextEditingController controller,
      {int maxLines = 1, TextInputType keyboard = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboard,
          decoration: InputDecoration(border: OutlineInputBorder()),
        ),
        SizedBox(height: 20),
      ],
    );
  }

  Widget buildDropdown(String label, String? value, List<String> options,
      ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
        DropdownButton<String>(
          value: value,
          isExpanded: true,
          hint: Text("Select $label"),
          items: options
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: onChanged,
        ),
        SizedBox(height: 20),
      ],
    );
  }
}
