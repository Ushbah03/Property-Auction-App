import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:semester_project/screens/about_us.dart';
import 'package:semester_project/screens/catalog_screen.dart';
import 'package:semester_project/screens/create_auction.dart';
import 'package:semester_project/screens/dashboard.dart';
import 'package:semester_project/screens/home_screen.dart';
import 'package:semester_project/screens/login.dart' show LoginScreen;
import 'package:semester_project/screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();   //  REQUIRED for Firebase
  runApp(MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "AuctionHub",
      theme: ThemeData(
        primaryColor: Color(0xFF5AA0E2),
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.light(
          primary: Color(0xFF5AA0E2),
          secondary: Color(0xFFCCE0FF),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Color(0xFF5AA0E2),
          foregroundColor: Colors.white,
          elevation: 10,
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => SplashScreen(),
        '/login': (context) =>LoginScreen(),
        '/home': (context) => HomeScreen(),
        '/about': (context) => AboutUsScreen(),
        '/catalog': (context) => CatalogScreen(),
        '/list': (context) => CreateAuctionScreen(),
        '/dashboard': (context) => DashboardScreen(),
      },
    );
  }
}
