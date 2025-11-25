import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class SideTabBarExample extends StatefulWidget {
  const SideTabBarExample({super.key});

  @override
  State<SideTabBarExample> createState() => _SideTabBarExampleState();
}

class _SideTabBarExampleState extends State<SideTabBarExample> {
  int selectedIndex = 0;

  List<dynamic> categoriesData = [];
  List<dynamic> servicesData = [];
  bool isLoading = true;

  // Fetch Categories API
  Future<void> fetchCategories() async {
    try {
      final response = await http.get(Uri.parse(
          "https://nagpalcholebhature.in/nagpals/franchise/services/manpowerservices/manpower_service_category/service_catgeory_get/service_catgeory_get.php"));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        if (jsonData["status"] == "success") {
          categoriesData = jsonData["data"];
          // After categories fetched, load services
          await fetchServices();
        }
      }
    } catch (e) {
      print("Error fetching categories: $e");
    }
  }

  // Fetch Services API
  Future<void> fetchServices() async {
    try {
      final response = await http.get(Uri.parse(
          "https://nagpalcholebhature.in/nagpals/franchise/services/manpowerservices/manpower_services/services_show/services_show.php"));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        if (jsonData["status"] == "success") {
          setState(() {
            servicesData = jsonData["data"];
            isLoading = false;
          });
        }
      } else {
        throw Exception("Failed to load services");
      }
    } catch (e) {
      print("Error fetching services: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  // ✅ Apply Manpower API
  Future<void> applyManpower(int serviceId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString("user_id") ?? "1";
    const String apiUrl =
        "https://nagpalcholebhature.in/nagpals/franchise/services/manpowerservices/marketing_service_apply/apply/apply.php";

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": userId,
          "service_id": serviceId,
        }),
      );

      final jsonResponse = jsonDecode(response.body);
      String message = jsonResponse["message"] ?? "Something went wrong";

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: jsonResponse["status"] == "success"
              ? Colors.green
              : Colors.redAccent,
        ),
      );
    } catch (e) {
      print("Error applying manpower: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Failed to apply manpower service."),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    fetchCategories();
  }

  // 👇 Function to get category-based image
  String getCategoryImage(String category) {
    if (category == "Chefs") {
      return "assets/images/chef-2.png";
    } else if (category == "Helpers") {
      return "assets/images/helper.png";
    } else {
      return "assets/images/other_role.png";
    }
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.sizeOf(context).width;
    double height = MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Row(
                children: [
                  /// 🌿 SIDE TAB BAR
                  Container(
                    width: width * 0.2,
                    decoration:
                        const BoxDecoration(color: Colors.transparent),
                    child: ListView.builder(
                      itemCount: categoriesData.length,
                      itemBuilder: (context, index) {
                        final isSelected = selectedIndex == index;
                        final category = categoriesData[index];
                        final imageUrl =
                            "https://nagpalcholebhature.in/nagpals/franchise/services/manpowerservices/manpower_service_category/service_catgeory_insert_and_update/${category["Image"]}";

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedIndex = index;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(
                              vertical: 10,
                              horizontal: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.yellow.shade100
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: isSelected
                                  ? Border.all(color: Colors.amber, width: 2)
                                  : null,
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                              horizontal: 6,
                            ),
                            child: Column(
                              children: [
                                Image.network(
                                  imageUrl,
                                  height: 28,
                                  width: 28,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.image_not_supported,
                                          size: 24, color: Colors.grey),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  category["Name"],
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.black,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  /// 🍎 MAIN CONTENT AREA
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _buildCategoryContent(selectedIndex, height),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  /// 🍱 MAIN CATEGORY CONTENT
  Widget _buildCategoryContent(int index, double hg) {
    if (categoriesData.isEmpty) return const SizedBox();
    final category = categoriesData[index]["Name"];

    // Filter services based on selected category name
    final filteredServices = servicesData
        .where((service) => service["category_name"] == category)
        .toList();

    return ListView(
      key: ValueKey(index),
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          category,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),

        // Show filtered services
        Wrap(
          children: List.generate(filteredServices.length, (i) {
            final service = filteredServices[i];
            final int serviceId = int.tryParse(service["service_id"].toString()) ?? 0;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: GestureDetector(
                onTap: () {
                  _showConfirmationDialog(serviceId);
                },
                child: Container(
                  width: double.infinity,
                  height: hg * 0.2,
                  decoration: BoxDecoration(
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black,
                        offset: Offset(2.5, 3),
                        blurRadius: 0,
                      ),
                    ],
                    image: const DecorationImage(
                      image: AssetImage("assets/images/bg4.png"),
                      fit: BoxFit.cover,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      // Left: Texts
                      Padding(
                        padding: const EdgeInsets.only(top: 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Container(
                                width: hg * 0.2,
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.amber.shade100,
                                  border: Border.all(
                                    color: Colors.amber,
                                    width: 2,
                                  ),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  service["service_name"],
                                  style: TextStyle(
                                    fontSize: hg * 0.015,
                                    fontWeight: FontWeight.bold,
                                    wordSpacing: 1,
                                    overflow: TextOverflow.ellipsis,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Text(
                                "₹${service["service_price"]}",
                                style: TextStyle(
                                  fontSize: hg * 0.023,
                                  fontFamily: 'Cera',
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 8, top: 4),
                              child: Text(
                                service["service_delivery_time"],
                                style: TextStyle(
                                  fontSize: hg * 0.017,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 👇 Image changes based on selected category
                      Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Image.asset(
                            getCategoryImage(category),
                            height: hg * 0.12,
                            fit: BoxFit.cover,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  // ✅ Confirmation Dialog
  void _showConfirmationDialog(int serviceId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Apply Manpower"),
          content: const Text("Are you sure you want to apply for this manpower service?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("No"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                applyManpower(serviceId);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
              ),
              child: const Text("Yes"),
            ),
          ],
        );
      },
    );
  }
}
