import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

Padding buildProductCard({
  required int index,
  required double height,
  required double width,
  required dynamic product,
  required Function addToCart,
  required List<bool> isAnimating,
  required Function? onCartUpdated,
  required Function setState,
}) {
  // 🧮 Random discount between 5–10%
  final random = Random();
  final discountPercent = 5 + random.nextInt(6); // 5–10%
  final originalPrice = double.tryParse(product.productPrice) ?? 0;
  final discountedPrice =
      (originalPrice - (originalPrice * discountPercent / 100)).toStringAsFixed(0);

  return Padding(
    padding: EdgeInsets.only(top: index == 0 ? 28 : 0),
    child: Column(
      children: [
        // 🔥 IMAGE + ADD BUTTON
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
                          final userId = prefs.getString("user_id") ?? "1";

                          setState(() {
                            isAnimating[index] = true;
                          });

                          await addToCart(
                            userId,
                            int.parse(product.productId.toString()),
                          );

                          if (onCartUpdated != null) {
                            await onCartUpdated();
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
                          scale: isAnimating[index] ? 1.2 : 1.0,
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOutBack,
                          child: Container(
                            width: 85,
                            height: 45,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.orangeAccent,
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.orange.withOpacity(0.5),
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

        // 🍴 PRODUCT NAME
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Align(
            alignment: Alignment.centerLeft,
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
        ),

        // 💰 PRICE SECTION
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              Text(
                "₹$discountedPrice ",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2ECC71),
                  fontFamily: 'Cera',
                ),
              ),
              Text(
                "₹${originalPrice.toStringAsFixed(0)}",
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  decoration: TextDecoration.lineThrough,
                  fontFamily: 'Cera',
                ),
              ),
              const SizedBox(width: 4),
              Text(
                "• $discountPercent% OFF",
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.orange,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Cera',
                ),
              ),
            ],
          ),
        ),

        // 📄 SUBTITLE
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Align(
            alignment: Alignment.centerLeft,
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
        ),

        const SizedBox(height: 14),
      ],
    ),
  );
}
