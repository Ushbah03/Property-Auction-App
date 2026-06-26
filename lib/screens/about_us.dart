import 'package:flutter/material.dart';
import 'package:semester_project/screens/side_menu.dart';

class AboutUsScreen extends StatefulWidget {
  @override
  _AboutUsScreenState createState() => _AboutUsScreenState();
}

class _AboutUsScreenState extends State<AboutUsScreen> {
  String activeTab = "buyers";
  List<bool> faqOpen = [false, false, false];

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      title: "About Us",     // 🔥 AppBar title now from MainLayout
      child: SingleChildScrollView(
        padding: EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Header Section -----------------------------
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  colors: [Color(0xFF1F4FA3), Color(0xFF4C7CE2)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    "Why Choose AuctionHub?",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 12),
                  Text(
                    "Secure, fast & transparent property auctions.",
                    style: TextStyle(color: Colors.white70, fontSize: 15),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            SizedBox(height: 25),

            // Feature Cards -------------------------------------------------
            _featureGrid(),

            SizedBox(height: 35),

            // Tabs Section -----------------------------------------------
            Text(
              "Who Benefits?",
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F4FA3)),
            ),
            SizedBox(height: 15),

            _tabs(),
            SizedBox(height: 10),
            _tabContent(),

            SizedBox(height: 35),

            // Testimonials ------------------------------------------------
            Text(
              "What Our Clients Say",
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F4FA3)),
            ),
            SizedBox(height: 15),
            _testimonial(),

            SizedBox(height: 35),

            // FAQ ---------------------------------------------------------
            Text(
              "Frequently Asked Questions",
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F4FA3)),
            ),
            SizedBox(height: 15),
            _faqBox(),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------------
  // FEATURE GRID
  // ----------------------------------------------------------------
  Widget _featureGrid() {
    List<Map<String, String>> data = [
      {
        "img": "https://cdn-icons-png.flaticon.com/512/3508/3508532.png",
        "title": "Fast Bidding",
        "desc": "Quick approval & instant updates."
      },
      {
        "img": "https://cdn-icons-png.flaticon.com/512/4457/4457135.png",
        "title": "Low Fees",
        "desc": "Zero hidden commissions."
      },
      {
        "img": "https://cdn-icons-png.flaticon.com/512/3064/3064197.png",
        "title": "Secure Payments",
        "desc": "Encrypted & protected data."
      },
      {
        "img": "https://cdn-icons-png.flaticon.com/512/9131/9131529.png",
        "title": "24/7 Support",
        "desc": "Always here to help you."
      }
    ];

    return GridView.builder(
      shrinkWrap: true,
      itemCount: data.length,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: MediaQuery.of(context).size.width > 650 ? 4 : 2,
        childAspectRatio: 0.80,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
      ),
      itemBuilder: (context, i) {
        return Container(
          padding: EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(color: Colors.black12, blurRadius: 6, spreadRadius: 1),
            ],
          ),
          child: Column(
            children: [
              Image.network(data[i]["img"]!, height: 55),
              SizedBox(height: 14),
              Text(
                data[i]["title"]!,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F4FA3),
                    fontSize: 15),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 6),
              Text(
                data[i]["desc"]!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54, fontSize: 13),
              ),
            ],
          ),
        );
      },
    );
  }

  // ----------------------------------------------------------------
  // TABS
  // ----------------------------------------------------------------
  Widget _tabs() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _tab("buyers", "Buyers"),
        _tab("owners", "Owners"),
        _tab("agents", "Agents"),
      ],
    );
  }

  Widget _tab(String id, String text) {
    bool select = (activeTab == id);
    return ElevatedButton(
      onPressed: () => setState(() => activeTab = id),
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        shape: StadiumBorder(),
        backgroundColor: select ? Color(0xFF1F4FA3) : Colors.white,
        foregroundColor: select ? Colors.white : Color(0xFF1F4FA3),
        elevation: select ? 3 : 0,
      ),
      child: Text(text, style: TextStyle(fontSize: 15)),
    );
  }

  Widget _tabContent() {
    Map<String, String> info = {
      "buyers": "Get early access to the best auction listings.",
      "owners": "Sell properties fast with our trusted platform.",
      "agents": "Grow your sales & connect with verified buyers."
    };

    return AnimatedContainer(
      duration: Duration(milliseconds: 250),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 6),
        ],
      ),
      child: Text(info[activeTab]!,
          style: TextStyle(color: Color(0xFF3D5A80), fontSize: 15)),
    );
  }

  // ----------------------------------------------------------------
  // TESTIMONIAL
  // ----------------------------------------------------------------
  Widget _testimonial() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 45,
            backgroundImage:
                NetworkImage("https://randomuser.me/api/portraits/men/32.jpg"),
          ),
          SizedBox(height: 12),
          Text(
            "“Very smooth experience. Transparent and secure process.”",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: Color(0xFF3D4F67)),
          ),
          SizedBox(height: 12),
          Text(
            "— Vladimir Musteata, CEO",
            style: TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------------
  // FAQ
  // ----------------------------------------------------------------
  Widget _faqBox() {
    List<String> q = [
      "How does the auction work?",
      "Are payments secure?",
      "Can I contact support?"
    ];

    List<String> a = [
      "Browse, bid, and get instant auction results.",
      "Yes. All payments are encrypted & highly secure.",
      "Our support is available 24/7 through chat or email."
    ];

    return Column(
      children: List.generate(q.length, (i) {
        return AnimatedContainer(
          duration: Duration(milliseconds: 250),
          margin: EdgeInsets.only(bottom: 12),
          padding: EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
          ),
          child: InkWell(
            onTap: () => setState(() => faqOpen[i] = !faqOpen[i]),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  q[i],
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F4FA3),
                      fontSize: 15),
                ),
                if (faqOpen[i])
                  Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      a[i],
                      style: TextStyle(color: Colors.black54, fontSize: 14),
                    ),
                  )
              ],
            ),
          ),
        );
      }),
    );
  }
}
