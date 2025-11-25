import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ShowServiceReq extends StatefulWidget {
  const ShowServiceReq({super.key});

  @override
  State<ShowServiceReq> createState() => _ShowServiceReqState();
}

class _ShowServiceReqState extends State<ShowServiceReq> {
  List<Map<String, dynamic>> requests = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchRequests();
  }

  Future<void> fetchRequests() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString("user_id") ?? "1";

    final url =
        "https://nagpalcholebhature.in/nagpals/franchise/services/servicesrequest/services_request_form/show_by_franchise/show_by_franchise.php?franchise_user_id=$userId";

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);

        setState(() {
          requests = data.map<Map<String, dynamic>>((item) {
            return {
              "id": item["services_request_id"],
              "media": item["services_media"],
              "message": item["services_message"] ?? "",
              "date": item["request_date"]["date"] ?? "",
              "category": item["service_category"] ?? "Unknown",
              "franchise": item["franchise_name"] ?? "",
              "place": item["franchise_place"] ?? "",
              "status": item["status"] ?? "",
            };
          }).toList();
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Future<void> deleteRequest(String id, String status) async {
    if (status.toLowerCase().trim() == "pending") {
      try {
        
        final response = await http.post(
          Uri.parse(
            "https://nagpalcholebhature.in/nagpals/franchise/services/servicesrequest/services_request_form/delete/delete.php",
          ),
          body: {"services_request_id": id.toString()},
        );

        if (response.statusCode == 200) {
          print(response.body);
          print(id.toString());
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Request deleted successfully")),
          );
          fetchRequests(); // refresh list
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Failed to delete: ${response.body}")),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Cannot delete, status is $status")),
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
                        "No service requests found",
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
                            border: Border.all(color: Colors.black, width: 2),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black,
                                offset: Offset(2.5, 3),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Media (Image / Placeholder)
                              CircleAvatar(
                                radius: 28,
                                backgroundColor: Colors.yellow.shade200,
                                backgroundImage: req["media"] != null
                                    ? NetworkImage(
                                        "https://nagpalcholebhature.in/nagpals/franchise/services/servicesrequest/services_request_form/apply/${req["media"]}",
                                      )
                                    : null,
                                child: req["media"] == null
                                    ? const Icon(
                                        Icons.image_not_supported,
                                        color: Colors.black54,
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 16),

                              // Details
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      req["date"],
                                      style: const TextStyle(
                                        fontFamily: "Cera",
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black54,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      req["category"],
                                      style: const TextStyle(
                                        fontFamily: "Cera",
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      req["message"],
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
                                          color: Colors.black38,
                                        ),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        req["status"],
                                        style: const TextStyle(
                                          fontFamily: "Cera",
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Delete button
                              IconButton(
                                onPressed: () {
                                  deleteRequest(
                                    req["id"].toString(),
                                    req["status"].toString(),
                                  );
                                },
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
