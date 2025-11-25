import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:http/http.dart' as http;
import 'package:nagpal_b2b_app/model/ProductModel.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MyGravyScreen extends StatefulWidget {
  final String categoryId;
  final String txt;
  final Future<void> Function()? onCartUpdated;

  const MyGravyScreen({
    super.key,
    required this.categoryId,
    required this.txt,
    this.onCartUpdated,
  });

  @override
  State<MyGravyScreen> createState() => _MyGravyScreenState();
}

class _MyGravyScreenState extends State<MyGravyScreen> {
  List<ProductModel> products = [];
  bool isLoading = true;
  Map<int, bool> isAnimating = {}; // Track animation per product

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    final url = Uri.parse(
      "https://nagpalcholebhature.in/nagpals/franchise/Product/product/products_show/product_show.php?category_id=${widget.categoryId}",
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List jsonResponse = jsonDecode(response.body);
      setState(() {
        products = jsonResponse.map((json) => ProductModel.fromJson(json)).toList();
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  /// 🔥 API Call when user clicks "ADD"
  Future<void> addToCart(String userId, int productId) async {
    final url = Uri.parse(
      "https://nagpalcholebhature.in/nagpals/franchise/add_to_cart_and_checkout/add_to_cart/add_to_cart_items/add_to_cart.php",
    );

    final body = {
      "user_id": userId.toString(),
      "product_id": productId.toString(),
      "quantity": "1",
    };

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );
      if (response.statusCode == 200) {
        debugPrint("✅ Added to cart: ${response.body}");
      } else {
        debugPrint("❌ Failed: ${response.body}");
      }
    } catch (e) {
      debugPrint("⚠️ Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4,),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 24),
          Expanded(
            child: MasonryGridView.count(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                final random = Random();
      
                // 🧠 Correct logic:
                // product.productPrice = actual price
                // fakeMRP = higher price (like 20%–40% more)
                // discountPercent = how much cheaper the actual price is
                final actualPrice = double.tryParse(product.productPrice) ?? 0;
                final increasePercent = 20 + random.nextInt(21); // 20–40%
                final fakeMRP = actualPrice / (1 - (increasePercent / 100));
                final discountPercent = ((fakeMRP - actualPrice) / fakeMRP * 100).toStringAsFixed(0);
      
                return Padding(
                  padding: EdgeInsets.only(top: index == 0 ? 28 : 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 🖼️ Product Image + Add Button
                      Container(
                        height: height * 0.26,
                        width: width * 0.5,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                          image: DecorationImage(
                            image: NetworkImage(
                              "https://nagpalcholebhature.in/nagpals/franchise/Product/product/product_insert_and_update/${product.productImage}",
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                Colors.black.withOpacity(0.4),
                                Colors.transparent,
                              ],
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    GestureDetector(
                                      onTap: () async {
                                        SharedPreferences prefs =
                                            await SharedPreferences.getInstance();
                                        final userId =
                                            prefs.getString("user_id") ?? "1";
      
                                        setState(() {
                                          isAnimating[index] = true;
                                        });
      
                                        await addToCart(
                                          userId,
                                          int.parse(product.productId.toString()),
                                        );
      
                                        if (widget.onCartUpdated != null) {
                                          await widget.onCartUpdated!();
                                        }
      
                                        Future.delayed(
                                          const Duration(milliseconds: 400),
                                          () {
                                            setState(() {
                                              isAnimating[index] = false;
                                            });
                                          },
                                        );
                                      },
                                      child: AnimatedScale(
                                        scale: isAnimating[index] == true
                                            ? 1.2
                                            : 1.0,
                                        duration:
                                            const Duration(milliseconds: 250),
                                        curve: Curves.easeOutBack,
                                        child: Container(
                                          width: 85,
                                          height: 45,
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(0.9),
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            border: Border.all(
                                              color: Colors.orangeAccent,
                                              width: 2,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.orange
                                                    .withOpacity(0.5),
                                                offset: const Offset(2, 3),
                                                blurRadius: 5,
                                              ),
                                            ],
                                          ),
                                          child: const Center(
                                            child: Text(
                                              "ADD",
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.orange,
                                                fontFamily: 'Cera',
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
      
                      const SizedBox(height: 10),
      
                      // 🍴 Product Name
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          product.productName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                            fontFamily: 'Cera',
                          ),
                        ),
                      ),
      
                      // 💰 Price with discount
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          children: [
                            Text(
                              "₹${actualPrice.toStringAsFixed(0)} ",
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2ECC71),
                                fontFamily: 'Cera',
                              ),
                            ),
                            Text(
                              "₹${fakeMRP.toStringAsFixed(0)}",
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                                decoration: TextDecoration.lineThrough,
                                fontFamily: 'Cera',
                              ),
                            ),
                            const SizedBox(width: 4),
                            FittedBox(
                              child: Text(
                                "• $discountPercent% OFF",
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.orange,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: 'Cera',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
      
                      // 📄 Subtitle
                      Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        child: Text(
                          product.productSubtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                            fontFamily: 'Cera',
                          ),
                        ),
                      ),
      
                      const SizedBox(height: 14),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
