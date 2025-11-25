import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:nagpal_b2b_app/pages/SubPages/NewScreen/BillReceiptPage.dart';
import 'package:timeline_tile/timeline_tile.dart';

class MarketingDetailsPage extends StatefulWidget {
  String id;
  MarketingDetailsPage({super.key,required this.id});

  @override
  State<MarketingDetailsPage> createState() => _MarketingDetailsPageState();
}

class _MarketingDetailsPageState extends State<MarketingDetailsPage> {
  bool isLoading = true;

  // Data holders
  String planTitle = "";
  String planBudget = "";
  String expectedImpact = "";
  double totalValue = 0;
  double discountedValue = 0;

  List<Map<String, dynamic>> services = [];
  List<Map<String, dynamic>> freebies = [];

  Future<void> fetchData() async {
    try {
      /// 1️⃣ Service Details
      final response1 = await http.post(
        Uri.parse(
            "https://nagpalcholebhature.in/nagpals/franchise/services/marketingservices/marketing_service_details/show_service_by_id/show_service_by_id.php"),
        body: {"service_id": widget.id},
      );

      /// 2️⃣ Service Impact
      final response2 = await http.post(
        Uri.parse(
            "https://nagpalcholebhature.in/nagpals/franchise/services/marketingservices/marketing_service_impact/marketing_services_impact_get_by_id/marketing_services_impact_get_by_id.php"),
        body: {"service_id": widget.id},
      );

      /// 3️⃣ Service Journey
      final response3 = await http.post(
        Uri.parse(
            "https://nagpalcholebhature.in/nagpals/franchise/services/marketingservices/marketing_service_journey/marketing_services_journey_get_by_id/marketing_services_journey_get_by_id.php"),
        body: {"service_id": widget.id},
      );

      /// 4️⃣ Service Add-ons
      final response4 = await http.post(
        Uri.parse(
            "https://nagpalcholebhature.in/nagpals/franchise/services/marketingservices/marketing_service_addon/marketing_service_addon_get_by_id/marketing_service_addon_get_by_id.php"),
        body: {"service_id": widget.id},
      );

      final data1 = jsonDecode(response1.body);
      final data2 = jsonDecode(response2.body);
      final data3 = jsonDecode(response3.body);
      final data4 = jsonDecode(response4.body);

      if (data1["status"] == "success") {
        planTitle = data1["data"]["service_name"];
        planBudget = data1["data"]["service_description"];
        totalValue = double.tryParse(data1["data"]["original_price"]) ?? 0;
        discountedValue = double.tryParse(data1["data"]["discount_price"]) ?? 0;
      }

      if (data2["status"] == "success") {
        final points = (data2["data"][0]["impact_points"] as List).join("\n• ");
        expectedImpact = "• $points";
      }

      if (data3["status"] == "success") {
        services = (data3["data"] as List)
            .map((item) => {
                  "title": item["name"],
                  "price": "₹${item["journey_price"]}",
                  "details": (item["description_points"] as List).join("\n• "),
                })
            .toList();
      }

      if (data4["status"] == "success") {
        freebies = (data4["data"] as List)
            .map((item) => {
                  "title": item["add_on_name"],
                  "oldPrice": "₹${item["add_on_price"]}",
                })
            .toList();
      }

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      print("Error fetching marketing details: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  @override
  Widget build(BuildContext context) {
    final Color mainColor = const Color(0xFFFF9800);

    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: Container(
        height: double.infinity,
        width: double.infinity,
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
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  centerTitle: true,
                  title: Image.asset(
                    "assets/images/logo.png",
                    fit: BoxFit.cover,
                    scale: 6,
                  ),
                ),
                const SizedBox(height: 12),

                /// 🌟 HEADER
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.black, width: 2),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black,
                        offset: Offset(2.5, 3),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        planTitle,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        planBudget,
                        style: TextStyle(
                          fontSize: 15,
                          fontFamily: "Cera",
                          color: Colors.grey.shade800,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                /// 🧭 EXECUTION STRATEGY
                const Text(
                  "Execution Journey",
                  style: TextStyle(
                    fontSize: 20,
                    fontFamily: "Cera",
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 18),

                ...List.generate(services.length, (index) {
                  final item = services[index];
                  return TimelineTile(
                    isFirst: index == 0,
                    isLast: index == services.length - 1,
                    alignment: TimelineAlign.manual,
                    lineXY: 0.15,
                    beforeLineStyle:
                        LineStyle(color: mainColor, thickness: 3),
                    indicatorStyle: IndicatorStyle(
                      width: 22,
                      color: mainColor,
                      indicatorXY: 0.4,
                    ),
                    endChild: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.black),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item["title"],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontFamily: "Cera",
                                fontSize: 17,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Price: ${item["price"]}",
                              style: TextStyle(
                                fontSize: 14,
                                fontFamily: "Cera",
                                color: Colors.grey.shade700,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              item["details"],
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.5,
                                fontFamily: "Cera",
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 30),

                /// 🎁 FREEBIES
                const Text(
                  "Exclusive Free Add-ons",
                  style: TextStyle(
                    fontSize: 20,
                    fontFamily: "Cera",
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                ...freebies.map(
                  (item) => TimelineTile(
                    isFirst: freebies.first == item,
                    isLast: freebies.last == item,
                    alignment: TimelineAlign.manual,
                    lineXY: 0.15,
                    beforeLineStyle: LineStyle(
                      color: Colors.teal.shade400,
                      thickness: 2,
                    ),
                    indicatorStyle: IndicatorStyle(
                      width: 20,
                      color: Colors.teal.shade400,
                      indicatorXY: 0.4,
                    ),
                    endChild: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.teal.shade50,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.teal.shade200,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item["title"],
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                  fontFamily: "Cera",
                                ),
                              ),
                            ),
                            RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: item["oldPrice"],
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 15,
                                      fontFamily: "Cera",
                                      decoration:
                                          TextDecoration.lineThrough,
                                      decorationColor: Colors.red,
                                    ),
                                  ),
                                  const TextSpan(
                                    text: " (FREE)",
                                    style: TextStyle(
                                      color: Colors.green,
                                      fontFamily: "Cera",
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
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

                const SizedBox(height: 30),

                /// 📈 EXPECTED IMPACT
                const Text(
                  "Expected Impact (Within 3 Months)",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontFamily: "Cera",
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black, width: 1),
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    expectedImpact,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.black87,
                      fontFamily: "Cera",
                      height: 1.5,
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                /// 💰 PRICE SUMMARY
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    border: const Border.symmetric(
                      vertical: BorderSide(color: Colors.black, width: 1),
                    ),
                    gradient: LinearGradient(
                      colors: [
                        mainColor.withOpacity(0.1),
                        mainColor.withOpacity(0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        "Total Value Delivered",
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: "Cera",
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "₹${totalValue.toStringAsFixed(0)}",
                        style: const TextStyle(
                          fontSize: 22,
                          color: Colors.red,
                          decoration: TextDecoration.lineThrough,
                          fontWeight: FontWeight.bold,
                          fontFamily: "Cera",
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "You Pay Only ₹${discountedValue.toStringAsFixed(0)}",
                        style: const TextStyle(
                          fontSize: 26,
                          fontFamily: "Cera",
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MarketingBillPage(id: widget.id,),
                      ),
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    height: 75,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 15),
                    decoration: BoxDecoration(
                      color: Colors.greenAccent.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.black, width: 2),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black,
                          offset: Offset(2.5, 3),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text(
                        "Grab your deal now 🎯",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          fontFamily: "Cera",
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
