import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:nagpal_b2b_app/pages/RoyaltyScreen.dart';
import 'package:nagpal_b2b_app/pages/SubPages/NewScreen/AssetsLibraryPage.dart';
import 'package:nagpal_b2b_app/pages/SubPages/NewScreen/FeedbackScreen.dart';
import 'package:nagpal_b2b_app/pages/SubPages/NewScreen/LicensingCompliancePage.dart';
import 'package:nagpal_b2b_app/pages/SubPages/NewScreen/MarketingReqPage.dart';
import 'package:nagpal_b2b_app/pages/SubPages/NewScreen/WalletHistoryPage.dart';
import 'package:nagpal_b2b_app/pages/SubPages/NewScreen/YouTubeChannelPage.dart';
import 'package:nagpal_b2b_app/pages/SubPages/allPandingDelivly.dart';
import 'package:nagpal_b2b_app/pages/YourServicesScreen.dart';

class OtherServicesPage extends StatelessWidget {
  const OtherServicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.sizeOf(context).width;
    double height = MediaQuery.sizeOf(context).height;
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 249, 236, 121),
        elevation: 0,
        centerTitle: true,
        title: Image.asset(
          "assets/images/logo.png",
          fit: BoxFit.cover,
          scale: 6,
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color.fromARGB(255, 249, 236, 121),
              Colors.grey.shade200,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: const [0.0001, 1.0],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            _iconGrid(height, width, context),

            const SizedBox(height: 16),

            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) {
                                return YouTubeChannelPage(
                                  apiKey:
                                      "AIzaSyBxFkDVIR7mr-uPsEWjmn3jlQ-Xj477Pjw",
                                  channelId: "UCYU1uo0xn454CqBcNCpNNRQ",
                                );
                              },
                            ),
                          );
                        },
                        child: _infoCard(
                          title: "Video Hub",
                          subtitle: "Nagpal Videos",
                          icon: Icons.video_collection_outlined,
                          color: Colors.amber.withOpacity(0.5),
                          hg: height,
                          wg: width,
                        ),
                      ),
                    ),

                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) {
                                return AssetsLibraryPage();
                              },
                            ),
                          );
                        },
                        child: _infoCard(
                          title: "Assets Library",
                          subtitle: "nagpal all assets",
                          icon: Icons.book,
                          color: Colors.amber.withOpacity(0.5),
                          hg: height,
                          wg: width,
                        ),
                      ),
                    ),
                  ],
                ),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) {
                                    return AllPandingDelivly();
                                  },
                                ),
                              );
                            },
                            child: _infoCard(
                              title: "Order Tracking",
                              subtitle: "Update score",
                              icon: Icons.location_on_outlined,
                              color: Colors.amber.withOpacity(0.5),
                              hg: height,
                              wg: width,
                            ),
                          ),

                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) {
                                    return RoyaltyScreen();
                                  },
                                ),
                              );
                            },
                            child: _infoCard(
                              title: "Royalty",
                              subtitle: "Pay & review Royalty",
                              icon: Icons.paypal_sharp,
                              color: Colors.amber.withOpacity(0.5),
                              hg: height,
                              wg: width,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) {
                                  return LicensingCompliancePage();
                                },
                              ),
                            );
                          },
                          child: Container(
                            height: 180,
                            decoration: BoxDecoration(
                              color: Colors.yellow.shade100,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.black),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black,
                                  offset: Offset(2.5, 3),
                                  blurRadius: 0,
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.amber.withOpacity(0.5),
                                    shape: BoxShape.circle,
                                  ),
                                  padding: const EdgeInsets.all(10),
                                  child: Icon(
                                    Icons.document_scanner_outlined,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "Licensing & Compliance",
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                          fontSize: height * 0.01,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "All Service form Licensing & Compliance",
                                        style: TextStyle(
                                          color: Colors.black54,
                                          fontSize: height * 0.01,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 10),

            // 🔹 Mutual Funds
            GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) {
                  return FeedbackScreen();
                },));
              },
              child: _infoCard(
                title: "Rating Us",
                subtitle: "give some review for myself",
                icon: Icons.star_half_rounded,
                color: Colors.greenAccent.withOpacity(0.15),
                hg: height,
                wg: width,
              ),
            ),

            const SizedBox(height: 16),

            // 🔹 Rewards Banner
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 0),
              child: CarouselSlider(
                options: CarouselOptions(
                  height: height * 0.1,
                  autoPlay: true,
                  enlargeCenterPage: true,
                  viewportFraction: 0.95,
                  aspectRatio: 16 / 9,
                  autoPlayInterval: const Duration(seconds: 3),
                  autoPlayAnimationDuration: const Duration(milliseconds: 800),
                  enableInfiniteScroll: true,
                ),
                items: List.generate(3, (index) {
                  return Builder(
                    builder: (BuildContext context) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 0),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          image: const DecorationImage(
                            image: AssetImage("assets/images/banner.jpeg"),
                            fit: BoxFit.cover,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 5,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🔸 Section Header Widget
  Widget _sectionHeader(String title, String actionText) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        Text(
          actionText,
          style: const TextStyle(
            color: Colors.blueAccent,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  // 🔸 Icon Grid
  Widget _iconGrid(double hg, double wg, BuildContext context) {
    final items = [
      {
        "icon": Icons.wallet,
        "text": "Wallet History",
        "class": const WalletHistoryPage(),
      },
      {
        "icon": Icons.request_quote_rounded,
        "text": "Marketing Req",
        "class": MarketingReqPage(),
      },
      {
        "icon": Icons.room_service_outlined,
        "text": "Service Request",
        "class": const AllPandingDelivly(),
      },
    ];

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.4),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.9)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: items.map((item) {
            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => item["class"] as Widget,
                  ),
                );
              },
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.30),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.30),
                          blurRadius: 0,
                          offset: const Offset(2, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(14),
                    child: Icon(
                      item["icon"] as IconData,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item["text"] as String,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: wg * 0.03,
                      fontFamily: 'Cera',
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // 🔸 Info Card Widget
  Widget _infoCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required double hg,
    required double wg,
  }) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.yellow.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black),
          boxShadow: const [
            BoxShadow(
              color: Colors.black,
              offset: Offset(2.5, 3),
              blurRadius: 0,
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              padding: const EdgeInsets.all(10),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: hg * 0.01,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: hg * 0.01,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
