import 'dart:convert';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CartScreen extends StatefulWidget {
  @override
  _CartScreenState createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<dynamic> cartItems = [];
  double totalAmount = 0.0;
  bool isLoading = true;

  List<dynamic> orderHistory = [];
  bool isLoadingHistory = true;

  String? userId;

  // 🔹 New royalty block status fields
  int _isBlocked = 0;
  String? _royaltyMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadUserAndFetchData();
  }

  Future<void> _updateQuantity(String cartId, String actionType) async {
    final url = Uri.parse(
      "https://nagpalcholebhature.in/nagpals/franchise/add_to_cart_and_checkout/add_to_cart/update_cart_quantity/update_cart_quantity.php",
    );

    try {
      final res = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"cart_id": cartId, "action_type": actionType}),
      );

      final data = jsonDecode(res.body);
      if (res.statusCode == 200 && data["status"] == "success") {
        print("✅ Updated qty: $data");
        fetchCart(); // refresh UI + total
      } else {
        print("❌ Failed: $data");
      }
    } catch (e) {
      print("⚠️ Error updating qty: $e");
    }
  }

  Map<String, List<dynamic>> _groupOrders(List<dynamic> orders) {
    final Map<String, List<dynamic>> grouped = {};

    for (var order in orders) {
      final orderId = order["checkout_id"].toString();
      if (!grouped.containsKey(orderId)) {
        grouped[orderId] = [];
      }
      grouped[orderId]!.add(order);
    }

    return grouped;
  }

  Future<void> _loadUserAndFetchData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    userId = prefs.getString("user_id") ?? "1"; // fallback for testing
    fetchCart();
    fetchOrderHistory();
    _fetchRoyaltyBlockStatus(); // 🔹 check royalty block status
  }

  // 🔹 NEW: fetch royalty status (is_blocked, message)
  Future<void> _fetchRoyaltyBlockStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    userId = prefs.getString("user_id") ?? "1";
    final url = Uri.parse(
      "https://nagpalcholebhature.in/nagpals/franchise/royalty/royalty_status/royalty_status.php",
    );

    try {
      final res = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": userId, 
        }),
      );

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded["status"] == "success" && decoded["data"] != null) {
          final data = decoded["data"];
          setState(() {
            _isBlocked = data["is_blocked"];
            _royaltyMessage = data["message"]?.toString();
          });
        }
      } else {
        print("Royalty status HTTP error: ${res.statusCode}");
      }
    } catch (e) {
      print("Error fetching royalty status: $e");
    }
  }

  Future<void> fetchCart() async {
    final url = Uri.parse(
      "https://nagpalcholebhature.in/nagpals/franchise/add_to_cart_and_checkout/add_to_cart/show_cart_by_user/show_cart.php?user_id=${userId}",
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded["status"] == "success") {
          final List<dynamic> data = decoded["data"];
          double total = 0.0;

          for (var item in data) {
            final price =
                double.tryParse(item["product_price"].toString()) ?? 0;
            final qty = double.tryParse(item["quantity"].toString()) ?? 0;
            total += price * qty;
          }

          setState(() {
            cartItems = data;
            totalAmount = total;
            isLoading = false;
          });
        } else {
          setState(() {
            isLoading = false;
          });
        }
      }
    } catch (e) {
      print("Error fetching cart: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> fetchOrderHistory() async {
    final url = Uri.parse(
      "https://nagpalcholebhature.in/nagpals/franchise/add_to_cart_and_checkout/order_details/order_history/order_history.php?user_id=${userId}",
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded["status"] == "success") {
          setState(() {
            orderHistory = decoded["data"];
            isLoadingHistory = false;
          });
        } else {
          setState(() {
            isLoadingHistory = false;
          });
        }
      }
    } catch (e) {
      print("Error fetching order history: $e");
      setState(() {
        isLoadingHistory = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color.fromARGB(255, 249, 236, 121),
        centerTitle: true,
        title: Image.asset(
          "assets/images/logo.png",
          fit: BoxFit.cover,
          scale: 6,
        ),
        bottom: TabBar(
          padding: EdgeInsets.symmetric(vertical: 4),
          controller: _tabController,
          labelColor: Colors.amber.shade900,
          dividerColor: Colors.transparent,
          unselectedLabelColor: Colors.black54,
          indicatorColor: Colors.amber.shade900,
          labelStyle: TextStyle(
            fontFamily: "Cera",
            fontWeight: FontWeight.bold,
          ),
          indicatorWeight: 2.5,
          tabs: [
            Tab(text: "CURRENT ORDER"),
            Tab(text: "ORDER HISTORY"),
          ],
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
            stops: [0.0001, 1.0],
          ),
        ),
        child: TabBarView(
          controller: _tabController,
          children: [
            // --- Current Order Screen ---
            Column(
              children: [
                Expanded(
                  child: isLoading
                      ? Center(child: CircularProgressIndicator())
                      : cartItems.isEmpty
                          ? Center(
                              child: Text(
                                "Add item to cart",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontFamily: "Cera",
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black54,
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding: EdgeInsets.all(12),
                              itemCount: cartItems.length,
                              itemBuilder: (context, index) {
                                final item = cartItems[index];
                                return _buildCartItem(
                                  item["product_name"],
                                  "₹${item["product_price"]}",
                                  "https://nagpalcholebhature.in/nagpals/franchise/Product/product/product_insert_and_update/${item["product_image"]}",
                                  item["quantity"],
                                  item["cart_id"].toString(),
                                );
                              },
                            ),
                ),

                // ✅ Show Checkout only if cart not empty
                if (cartItems.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 15,
                      ),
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
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Total",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.black54,
                                  fontFamily: "Cera",
                                ),
                              ),
                              Text(
                                "₹${totalAmount.toStringAsFixed(2)}",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontFamily: "Cera",
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          ElevatedButton(
                            onPressed: () {
                              // 🔹 Block checkout if royalty is_blocked == 1
                              if (_isBlocked == 1) {
                                AwesomeDialog(
                                  btnCancelColor: Colors.red.shade300,
                                  dialogBackgroundColor:
                                      Colors.yellow.shade100,
                                  titleTextStyle:
                                      const TextStyle(fontFamily: "Cera"),
                                  context: context,
                                  dialogType: DialogType.error,
                                  animType: AnimType.rightSlide,
                                  title: 'Royalty Blocked',
                                  desc: _royaltyMessage ??
                                      'You are blocked until royalty payment.',
                                  btnCancelOnPress: () {},
                                ).show();
                                return;
                              }

                              // your checkout dialog logic unchanged
                              AwesomeDialog(
                                btnCancelColor: Colors.red.shade300,
                                btnOkColor: Colors.lightGreen,
                                dialogBackgroundColor: Colors.yellow.shade100,
                                titleTextStyle: TextStyle(fontFamily: "Cera"),
                                context: context,
                                dialogType: DialogType.success,
                                animType: AnimType.rightSlide,
                                title: 'Buying Item',
                                desc: 'money will deducted from your wallet',
                                btnCancelOnPress: () {},
                                btnOkOnPress: () async {
                                  final url = Uri.parse(
                                    "https://nagpalcholebhature.in/nagpals/franchise/add_to_cart_and_checkout/checkout/checkout_cart/checkout_cart.php",
                                  );
                                  final res = await http.post(
                                    url,
                                    body: jsonEncode({"user_id": userId}),
                                  );
                                  final data = jsonDecode(res.body);
                                  if (data['status'] == "success") {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          "Checkout Done now you can tark your order",
                                        ),
                                      ),
                                    );

                                    fetchCart();
                                  }
                                  if (data['status'] == "error") {
                                    AwesomeDialog(
                                      btnCancelColor: Colors.red.shade300,
                                      btnOkColor: Colors.lightGreen,
                                      dialogBackgroundColor:
                                          Colors.yellow.shade100,
                                      titleTextStyle: TextStyle(
                                        fontFamily: "Cera",
                                      ),
                                      context: context,
                                      dialogType: DialogType.error,
                                      animType: AnimType.rightSlide,
                                      title: 'Insufficient Balance',
                                      desc: 'Your Wallet insufficient balance',
                                      btnCancelOnPress: () {},
                                    ).show();
                                  }
                                },
                              ).show();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amber,
                              shape: StadiumBorder(),
                              padding: EdgeInsets.symmetric(
                                horizontal: 30,
                                vertical: 12,
                              ),
                            ),
                            child: Text(
                              "Checkout",
                              style: TextStyle(
                                color: Colors.black,
                                fontFamily: "Cera",
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),

            // --- Order History Screen (Dynamic) ---
            isLoadingHistory
                ? Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: EdgeInsets.all(12),
                    itemCount: _groupOrders(orderHistory).length,
                    itemBuilder: (context, index) {
                      final groupedOrders = _groupOrders(orderHistory);
                      final orderId = groupedOrders.keys.elementAt(index);
                      final orderData = groupedOrders[orderId]!;

                      final date = orderData.first["created_at"]["date"]
                          .toString();
                      final total = "₹${orderData.first["total_amount"]}";

                      // build list of items
                      final items = orderData
                          .map<Map<String, String>>((order) {
                        return {
                          "item": order["product_name"].toString(),
                          "qty": "${order["quantity"]} pcs",
                          "price": "₹${order["product_price"]}",
                        };
                      }).toList();

                      return _buildOrderHistory(orderId, date, items, total);
                    },
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartItem(
    String title,
    String price,
    String img,
    int qty,
    String cartId,
  ) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Slidable(
        endActionPane: ActionPane(
          motion: const StretchMotion(),
          children: [
            SlidableAction(
              onPressed: (context) async {
                final url = Uri.parse(
                  "https://nagpalcholebhature.in/nagpals/franchise/add_to_cart_and_checkout/add_to_cart/remove_from_cart/remove_from_cart.php",
                );
                final res = await http.post(
                  url,
                  body: jsonEncode({"cart_id": cartId}),
                );
                final data = jsonDecode(res.body);
                if (res.statusCode == 200) {
                  print("Removed: $data");
                  fetchCart(); // refresh
                }
              },
              icon: Icons.delete,
              backgroundColor: Colors.red,
              borderRadius: BorderRadius.circular(12),
            ),
          ],
        ),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.yellow.shade100,
            border: Border.all(color: Colors.black, width: 0.5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // product image
                Container(
                  height: 60,
                  width: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: DecorationImage(
                      image: NetworkImage(img),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // name & price
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontFamily: "Cera",
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        price,
                        style: const TextStyle(
                          color: Colors.black54,
                          fontFamily: "Cera",
                        ),
                      ),
                    ],
                  ),
                ),

                // ✅ Qty Control (+/-)
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove, color: Colors.red),
                      onPressed: () async {
                        if (qty > 1) {
                          await _updateQuantity(cartId, "decrease");
                        }
                      },
                    ),
                    Text(
                      "$qty",
                      style: const TextStyle(
                        fontFamily: "Cera",
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add, color: Colors.green),
                      onPressed: () async {
                        await _updateQuantity(cartId, "increase");
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrderHistory(
    String orderId,
    String date,
    List<Map<String, String>> items,
    String total,
  ) {
    return Card(
      margin: EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.yellow.shade100,
          border: Border.all(color: Colors.grey.shade500, width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Order #$orderId",
                    style: TextStyle(
                      fontFamily: "Cera",
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    date,
                    style: TextStyle(color: Colors.black54, fontFamily: "Cera"),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Column(
                children: items
                    .map(
                      (item) => Padding(
                        padding: EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              item["item"]!,
                              style: TextStyle(
                                fontSize: 14,
                                fontFamily: "Cera",
                              ),
                            ),
                            Text(
                              item["qty"]!,
                              style: TextStyle(
                                color: Colors.black54,
                                fontFamily: "Cera",
                              ),
                            ),
                            Text(
                              item["price"]!,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontFamily: "Cera",
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
              Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Total: $total",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontFamily: "Cera",
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
