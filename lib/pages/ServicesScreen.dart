import 'dart:convert';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:http/http.dart' as http;
import 'package:nagpal_b2b_app/widgets/ServicesReqPage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ServiceScreen extends StatefulWidget {
  const ServiceScreen({super.key});

  @override
  State<ServiceScreen> createState() => _ServiceScreenState();
}

class _ServiceScreenState extends State<ServiceScreen> {
  late Future<List<dynamic>> manpowerServices;
  late Future<List<dynamic>> marketingServices;

  @override
  void initState() {
    super.initState();
    manpowerServices = fetchManpowerServices();
    marketingServices = fetchMarketingServices();
  }

  Future<List<dynamic>> fetchManpowerServices() async {
    final url = Uri.parse(
      "https://nagpalcholebhature.in/nagpals/franchise/services/manpowerservices/services_show/services_show.php",
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["data"];
    } else {
      throw Exception("Failed to load services");
    }
  }

  Future<List<dynamic>> fetchMarketingServices() async {
    final url = Uri.parse(
      "https://nagpalcholebhature.in/nagpals/franchise/services/marketingservices/show_services/show_services.php",
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["data"];
    } else {
      throw Exception("Failed to load marketing services");
    }
  }

  @override
  Widget build(BuildContext context) {
    // Screen height
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color.fromARGB(255, 249, 236, 121),
                Colors.grey.shade200,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              stops: [0.0001, 1.0],
            ),
          ),
          child: SafeArea(
            child: NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) => [
                SliverToBoxAdapter(
                  child: Column(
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
                      const SizedBox(height: 6),
                      TabBar(
                        labelStyle: const TextStyle(
                          color: Colors.black,
                          fontFamily: "Cera",
                        ),
                        indicatorColor: Colors.amber,
                        dividerColor: Colors.transparent,
                        tabs: [
                          Tab(
                            text: "ManPower",
                            icon: Image.asset(
                              "assets/images/icons/manpower.png",
                            ),
                          ),
                          Tab(
                            text: "Marketing",
                            icon: Image.asset(
                              "assets/images/icons/marketing.png",
                            ),
                          ),
                          Tab(
                            text: "Services",
                            icon: Image.asset(
                              "assets/images/icons/services.png",
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              body: TabBarView(
                children: [
                  // ✅ ManPower Tab (Dynamic)
                  FutureBuilder<List<dynamic>>(
                    future: manpowerServices,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (snapshot.hasError) {
                        return Center(child: Text("Error: ${snapshot.error}"));
                      } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Center(
                          child: Text("No services available"),
                        );
                      } else {
                        final services = snapshot.data!;
                        return ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: services.length,
                          itemBuilder: (context, index) {
                            final service = services[index];
                            return manpowerPart(
                              service["service_name"] ?? "Helper",
                              service["service_description"] ??
                                  "No description available",
                              service["service_delivery_time"] ?? "N/A",
                              service["service_price"] ?? "0.00",
                              service["service_id"].toString(),
                              context,
                              width,
                              height
                            );
                          },
                        );
                      }
                    },
                  ),

                  // ✅ Marketing Tab (Dynamic with same UI)
                  FutureBuilder<List<dynamic>>(
                    future: marketingServices,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (snapshot.hasError) {
                        return Center(child: Text("Error: ${snapshot.error}"));
                      } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Center(
                          child: Text("No marketing services"),
                        );
                      } else {
                        final services = snapshot.data!;
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 20,
                          ),
                          child: MasonryGridView.count(
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            itemCount: services.length,
                            itemBuilder: (context, index) {
                              final service = services[index];
                              final imageUrl = service["service_image"] != null
                                  ? "https://nagpalcholebhature.in/nagpals/franchise/services/marketingservices/insert_and_update_service/marketing_services/${service["service_image"]}"
                                  : "https://via.placeholder.com/200"; // fallback
                              return Column(
                                children: [
                                  GestureDetector(
                                    onTap: () async {
                                      SharedPreferences prefs =
                                          await SharedPreferences.getInstance();
                                      final userId =
                                          prefs.getString("user_id") ?? "1";
                                      AwesomeDialog(
                                        btnCancelColor: Colors.red.shade300,
                                        btnOkColor: Colors.lightGreen,
                                        dialogBackgroundColor:
                                            Colors.yellow.shade100,
                                        titleTextStyle: TextStyle(
                                          fontFamily: "Cera",
                                        ),
                                        context: context,
                                        dialogType: DialogType.infoReverse,
                                        animType: AnimType.rightSlide,
                                        title: 'Marketing Services',
                                        desc:
                                            'Your are Request For A Marketing',
                                        btnCancelOnPress: () {},
                                        btnOkOnPress: () async {
                                          final url = Uri.parse(
                                            "https://nagpalcholebhature.in/nagpals/franchise/services/manpower_and_marketing_services_apply/apply/apply.php",
                                          );
                                          final res = await http.post(
                                            url,
                                            body: jsonEncode({
                                              "user_id": userId.toString(),
                                              "service_id":
                                                  service['service_id'],
                                              "service_type": "Marketing",
                                            }),
                                          );
                                          if (res.statusCode == 200) {
                                            print(res.body);
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                backgroundColor:
                                                    Colors.lightGreen,
                                                content: Text(
                                                  "You Apply For MarKeting",
                                                ),
                                              ),
                                            );
                                          }
                                        },
                                      ).show();
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.all(8),
                                      height: height * 0.25,
                                      width: width * 0.5,
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: Colors.amber,
                                          width: 3,
                                        ),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Colors.amber,
                                            offset: Offset(3, 4),
                                            blurRadius: 0,
                                          ),
                                        ],
                                        borderRadius: BorderRadius.circular(8),
                                        image: DecorationImage(
                                          image: NetworkImage(imageUrl),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                        ),
                                        child: SizedBox(
                                          width: width * 0.38,
                                          child: Text(
                                            service["service_name"] ??
                                                "Unknown Service",
                                            style: const TextStyle(
                                              overflow: TextOverflow.ellipsis,
                                              fontSize: 18,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.black,
                                              fontFamily: 'Cera',
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                        ),
                                        child: Text(
                                          "₹${service["service_price"] ?? "0.00"}",
                                          style: TextStyle(
                                            fontSize: width * 0.05,
                                            fontWeight: FontWeight.bold,
                                            color: Color.fromARGB(
                                              255,
                                              66,
                                              157,
                                              69,
                                            ),
                                            fontFamily: 'Cera',
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                ],
                              );
                            },
                          ),
                        );
                      }
                    },
                  ),

                  ServicesPart(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

//
// ✅ Manpower Part (UI unchanged, just filled with API data)
//
Widget manpowerPart(
  String serviceName,
  String description,
  String delivery,
  String price,
  String serviceId,
  BuildContext context,
  double wdt,
  double hgt,
) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    child: GestureDetector(
      onTap: () {
        AwesomeDialog(
          btnCancelColor: Colors.red.shade300,
          btnOkColor: Colors.lightGreen,
          dialogBackgroundColor: Colors.yellow.shade100,
          titleTextStyle: TextStyle(fontFamily: "Cera"),
          context: context,
          dialogType: DialogType.infoReverse,
          animType: AnimType.rightSlide,
          title: 'Manpower Services',
          desc: 'Your are Request For A Manpower',
          btnCancelOnPress: () {},
          btnOkOnPress: () async {
            SharedPreferences prefs = await SharedPreferences.getInstance();
            final userId = prefs.getString("user_id") ?? "1";
            final url = Uri.parse(
              "https://nagpalcholebhature.in/nagpals/franchise/services/manpower_and_marketing_services_apply/apply/apply.php",
            );
            final res = await http.post(
              url,
              body: jsonEncode({
                "user_id": userId.toString(),
                "service_id": serviceId,
                "service_type": "Manpower",
              }),
            );
            if (res.statusCode == 200) {
              print(res.body);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: Colors.lightGreen,
                  content: Text("You Apply For ManPower"),
                ),
              );
            }
          },
        ).show();
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.amber, width: 2),
          boxShadow: const [
            BoxShadow(color: Colors.amber, offset: Offset(3, 4), blurRadius: 0),
          ],
          gradient: LinearGradient(
            colors: [Colors.white70, Colors.yellow.shade100],
          ),
          borderRadius: const BorderRadius.only(
            topRight: Radius.circular(18),
            bottomLeft: Radius.circular(18),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.amber,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "→ $serviceName",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(description, style: const TextStyle(fontSize: 14,overflow: TextOverflow.ellipsis)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        delivery,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(Icons.star, color: Colors.amber, size: 18),
                      const Icon(Icons.star, color: Colors.amber, size: 18),
                      const Icon(Icons.star, color: Colors.amber, size: 18),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.yellow.shade100,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.black12),
              ),
              child: Text(
                "₹$price",
                style: TextStyle(
                  color: Colors.amber.shade900,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}