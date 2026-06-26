// lib/widgets/main_layout.dart
import 'package:flutter/material.dart';

class MainLayout extends StatelessWidget {
  final Widget child;
  final String title;

  const MainLayout({super.key, required this.child, this.title = "AuctionHub"});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar visible on all screens (controlled here)
      appBar: AppBar(
        elevation: 0,
        title: Text(title),
        automaticallyImplyLeading: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1f4fa3), Color(0xFF1e5fff)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),

      //  Drawer
      drawer: Drawer(
        child: Container(
          color: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1f4fa3), Color(0xFF1e5fff)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: DrawerHeader(
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundImage:
                            AssetImage("assets/images/auction_logo.png"),
                      ),
                      const SizedBox(width: 16),
                      const Text(
                        "AuctionHub",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),

              // Drawer items — use named routes
              _drawerItem(context, Icons.home, "Home", "/home"),
              _drawerItem(context, Icons.category, "Catalog", "/catalog"),
              _drawerItem(context, Icons.info_outline, "About Us", "/about"),
              _drawerItem(context, Icons.add_business_sharp, "List Property", "/list"),
              _drawerItem(context, Icons.dashboard, "Dashboard", "/dashboard"),

              const Spacer(),

              _drawerItem(context, Icons.logout, "Logout", null, onTap: () async {
  Navigator.pop(context); // close drawer first


  // 2. Navigate to login screen and remove all previous routes
  Navigator.pushNamedAndRemoveUntil(
    context,
    "/login", // your login route
    (Route<dynamic> route) => false, // removes all previous screens
  );
}),

            ],
          ),
        ),
      ),

      body: child,
    );
  }

  Widget _drawerItem(BuildContext context, IconData icon, String title, String? route,
      {VoidCallback? onTap}) {
    final handler = onTap ??
        () {
          Navigator.pop(context); // close drawer
          if (route != null) {
            // replace current screen
            Navigator.pushReplacementNamed(context, route);
          }
        };

    return InkWell(
      onTap: handler,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF1f4fa3)),
            const SizedBox(width: 16),
            Text(title, style: const TextStyle(fontSize: 16, color: Color(0xFF1a2a45))),
          ],
        ),
      ),
    );
  }
}
