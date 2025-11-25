import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:nagpal_b2b_app/pages/DeliveryScreen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AllPandingDelivly extends StatefulWidget {
  const AllPandingDelivly({super.key});

  @override
  State<AllPandingDelivly> createState() => _AllPandingDelivlyState();
}

class _AllPandingDelivlyState extends State<AllPandingDelivly> {
  List<Map<String, dynamic>> orders = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString("user_id") ?? "1";

    final url =
        "https://nagpalcholebhature.in/nagpals/franchise/add_to_cart_and_checkout/order_details/pending_orders_by_user/pending_orders.php?user_id=$userId";

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonRes = json.decode(response.body);

        if (jsonRes["status"] == "success" && jsonRes["data"] != null) {
          final List data = jsonRes["data"];

          // Store complete orders with header + items
          List<Map<String, dynamic>> temp = [];
          for (var order in data) {
            temp.add({
              "tracking_id": order["order_header"]["tracking_id"],
              "current_status": order["order_header"]["current_status"],
              "total_amount": order["order_header"]["total_amount"],
              "order_items": order["order_items"] ?? [],
            });
          }

          setState(() {
            orders = temp;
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
                  : orders.isEmpty
                  ? const Center(
                      child: Text(
                        "No pending deliveries found",
                        style: TextStyle(
                          fontFamily: "Cera",
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: orders.length,
                      itemBuilder: (context, index) {
                        final order = orders[index];
                        final items = order["order_items"] as List;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 20),
                          padding: const EdgeInsets.all(14),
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header (Order ID + Status)
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Order ID: ${order["tracking_id"]}",
                                    style: const TextStyle(
                                      fontFamily: "Cera",
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.shade200,
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: Colors.black54),
                                    ),
                                    child: Text(
                                      order["current_status"],
                                      style: const TextStyle(
                                        fontFamily: "Cera",
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              const Divider(thickness: 1.5),

                              // List of products inside the same order
                              Column(
                                children: items.map<Widget>((item) {
                                  return ListTile(
                                    leading: CircleAvatar(
                                      radius: 24,
                                      backgroundImage:
                                          item["product_image"] != null
                                          ? NetworkImage(
                                              "https://nagpalcholebhature.in/nagpals/franchise/Product/product/product_insert_and_update/${item["product_image"]}",
                                            )
                                          : null,
                                      backgroundColor: Colors.yellow.shade200,
                                      child: item["product_image"] == null
                                          ? const Icon(
                                              Icons.fastfood,
                                              color: Colors.black54,
                                            )
                                          : null,
                                    ),
                                    title: Text(
                                      item["product_name"],
                                      style: const TextStyle(
                                        fontFamily: "Cera",
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    subtitle: Text(
                                      "Qty: ${item["quantity"]} • ₹${item["product_price"]}",
                                      style: const TextStyle(
                                        fontFamily: "Cera",
                                        fontSize: 13,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),

                              const Divider(thickness: 1.5),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  "Total: ₹${order["total_amount"]}",
                                  style: const TextStyle(
                                    fontFamily: "Cera",
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 8),

                              // Button to go to details page with tracking_id
                              Align(
                                alignment: Alignment.centerRight,
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => DeliveryScreen(
                                          trackingId: order["tracking_id"]
                                              .toString(),
                                        ),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.black,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text("View Details"),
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

// Dummy OrderDetailsPage just for navigation example
class OrderDetailsPage extends StatelessWidget {
  final int trackingId;
  const OrderDetailsPage({super.key, required this.trackingId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Order #$trackingId")),
      body: Center(
        child: Text(
          "Details of Order ID $trackingId",
          style: const TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
