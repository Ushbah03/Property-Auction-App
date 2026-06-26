import 'dart:async';
import 'package:flutter/material.dart';
import 'package:semester_project/screens/first_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => FirstScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(

        // ⭐ NEW BLUE GRADIENT
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFCCE0FF), // light blue
              Color(0xFF5AA0E2), // medium blue
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),

        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              // Logo Box 
              Container(
                height: 250,
                width: 150,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Image.asset("assets/images/auction_logo.png"),
              ),

              SizedBox(height: 20),

              // ⭐ UPDATED BLUE HEADING
              Text(
                "AuctionHub",
                style: TextStyle(
                  fontSize: 30,
                  color: Color(0xFF1A2A45), // dark navy blue
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),

              SizedBox(height: 5),

              // ⭐ UPDATED BLUE TAGLINE
              Text(
                "Buy. Sell. Win.",
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF4A6A8C), // soft blue
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
