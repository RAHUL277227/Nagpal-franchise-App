import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class YourServicesScreen extends StatefulWidget {
  const YourServicesScreen({super.key});

  @override
  State<YourServicesScreen> createState() => _YourServicesScreenState();
}

class _YourServicesScreenState extends State<YourServicesScreen> {
  List<Map<String, dynamic>> requests = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchServices();
  }

  // 🔹 Fetch applied manpower services
  Future<void> fetchServices() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString("user_id") ?? "11";

    const url =
        "https://nagpalcholebhature.in/nagpals/franchise/services/manpowerservices/marketing_service_apply/show_by_user/show_by_user.php";

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"user_id": userId}),
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        if (jsonResponse["status"] == "success") {
          final List data = jsonResponse["data"];

          setState(() {
            requests = data.map<Map<String, dynamic>>((item) {
              return {
                "apply_id": item["apply_id"].toString(),
                "title": "Manpower",
                "subtitle": item["service_name"] ?? "No Name",
                "price": item["service_price"] != null
                    ? "₹${item["service_price"]}"
                    : "Not Set",
                "status": item["status"] ?? "Pending",
                "icon": Icons.people,
              };
            }).toList();
            isLoading = false;
          });
        } else {
          setState(() => isLoading = false);
        }
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  // 🔹 Delete applied service
  Future<void> deleteService(String applyId, String status) async {
    // Prevent deletion if Approved
    if (status == "Approved") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            "The status is approved, you cannot delete this item.",
          ),
        ),
      );
      return;
    }

    const deleteUrl =
        "https://nagpalcholebhature.in/nagpals/franchise/services/manpowerservices/marketing_service_apply/delete_application/delete_application.php";

    try {
      final response = await http.post(
        Uri.parse(deleteUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"apply_id": applyId}),
      );

      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);

        // Show API response message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor:
                res["status"] == "success" ? Colors.green : Colors.red,
            content: Text(res["message"] ?? "Unknown response"),
          ),
        );

        // Refresh only if deleted successfully
        if (res["status"] == "success") {
          fetchServices();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.red,
            content: Text("Failed to delete item."),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error deleting item")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color.fromARGB(255, 249, 236, 121),
              Colors.grey.shade200,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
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
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : requests.isEmpty
                      ? const Center(
                          child: Text(
                            "No services found",
                            style: TextStyle(
                              fontFamily: "Cera",
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: requests.length,
                          itemBuilder: (context, index) {
                            final req = requests[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.amber.shade100,
                                borderRadius: BorderRadius.circular(6),
                                border:
                                    Border.all(color: Colors.black, width: 2),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black,
                                    offset: Offset(2.5, 3),
                                    blurRadius: 0,
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: const Color.fromARGB(
                                      255,
                                      249,
                                      236,
                                      121,
                                    ),
                                    radius: 28,
                                    child: Icon(
                                      req["icon"],
                                      color: Colors.black,
                                      size: 28,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          req["title"],
                                          style: const TextStyle(
                                            fontFamily: "Cera",
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          req["subtitle"],
                                          style: TextStyle(
                                            fontFamily: "Cera",
                                            fontSize: 14,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.lightGreen.shade300,
                                            border: Border.all(
                                                color: Colors.black38),
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            req["price"],
                                            style: const TextStyle(
                                              fontFamily: "Cera",
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          "Status: ${req["status"]}",
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: req["status"] == "Approved"
                                                ? Colors.green
                                                : Colors.orange,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => deleteService(
                                      req["apply_id"].toString(),
                                      req["status"].toString(),
                                    ),
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
