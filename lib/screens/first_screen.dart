import 'package:flutter/material.dart';
import 'package:semester_project/screens/login.dart';

class FirstScreen extends StatefulWidget {
  const FirstScreen({super.key});

  @override
  State<FirstScreen> createState() => _FirstScreenState();
}

class _FirstScreenState extends State<FirstScreen> {
  final PageController _pageController = PageController();
  int currentPage = 0;

  final List<Map<String, String>> pages = [
    {
      "image": "assets/images/auction_logo.png",
      "title": "Buy & Sell Easily",
      "subtitle": "Auction items anytime, anywhere."
    },
    {
      "image": "assets/images/auction_logo.png",
      "title": "Real-Time Bidding",
      "subtitle": "Place your bids instantly."
    },
    {
      "image": "assets/images/auction_logo.png",
      "title": "Win What You Love",
      "subtitle": "Find amazing deals & rare items."
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(

        //  NEW BLUE GRADIENT 
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFCCE0FF), // light blue
              Color(0xFF5AA0E2), // medium blue
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: Column(
          children: [
            // PAGE VIEW
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: pages.length,
                onPageChanged: (index) => setState(() => currentPage = index),
                itemBuilder: (context, index) {
                  final data = pages[index];
                  return buildPage(
                    data["image"]!,
                    data["title"]!,
                    data["subtitle"]!,
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            // BUTTON (only color changed)
            Padding(
              padding: const EdgeInsets.all(20),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),

                  //  Button colors updated
                  backgroundColor: Colors.white,
                  foregroundColor: Color(0xFF1A2A45), // dark navy text
                ),

                onPressed: () {
                  if (currentPage == pages.length - 1) {
                    Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (context) => LoginScreen()));
                  } else {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeIn,
                    );
                  }
                },

                child: Text(
                  currentPage == pages.length - 1 ? "Get Started" : "Next",
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget buildPage(String image, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(image, height: 230),
          const SizedBox(height: 40),

          //  NEW BLUE HEADING TEXT
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF1A2A45), // dark navy
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 15),

          //  NEW BLUE SUBTITLE TEXT
          Text(
            subtitle,
            style: const TextStyle(
              color: Color(0xFF4A6A8C), // soft blue
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
