import 'dart:convert';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class RoyaltyScreen extends StatefulWidget {
  const RoyaltyScreen({super.key});

  @override
  State<RoyaltyScreen> createState() => _RoyaltyScreenState();
}

class _RoyaltyScreenState extends State<RoyaltyScreen> {
  String amount = "0";
  String nextCycle = "";
  bool isLoading = true;
  int canPay = 0; // 👈 New variable for button enable/disable

  @override
  void initState() {
    super.initState();
    fetchRoyalty();
    fetchRoyaltyStatus(); // 👈 check can_pay
  }

  Future<void> payRoyalty() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString("user_id") ?? "1"; // fallback for now

    AwesomeDialog(
      btnCancelColor: Colors.red.shade300,
      btnOkColor: Colors.lightGreen,
      dialogBackgroundColor: Colors.yellow.shade100,
      titleTextStyle: const TextStyle(fontFamily: "Cera"),
      context: context,
      dialogType: DialogType.success,
      animType: AnimType.rightSlide,
      title: 'Royalty Pay',
      desc: 'money will deducted from your wallet',
      btnCancelOnPress: () {},
      btnOkOnPress: () async {
        final url = Uri.parse(
          "https://nagpalcholebhature.in/nagpals/franchise/royalty/pay_royalty/pay_royalty.php",
        );

        try {
          final res = await http.post(url, body: {"user_id": userId});
          if (res.statusCode == 200) {
            final data = jsonDecode(res.body);

            if (data["status"] == "success") {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    backgroundColor: Colors.green,
                    content: Text("Royalty Pay Success")),
              );
              fetchRoyalty(); // refresh values
              fetchRoyaltyStatus(); // refresh can_pay
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    backgroundColor: Colors.red,
                    content: Text("Insufficient wallet balance")),
              );
            }
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Error: ${res.statusCode}")),
            );
          }
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Exception: $e")),
          );
        }
      },
    ).show();
  }

  /// UPDATED: use POST API show_royalties_by_user_unpaid.php
  Future<void> fetchRoyalty() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString("user_id") ?? "1";

    final url = Uri.parse(
      "https://nagpalcholebhature.in/nagpals/franchise/royalty/show_royalties_by_user_unpaid/show_royalties_by_user_unpaid.php",
    );

    try {
      setState(() {
        isLoading = true;
      });

      final resp = await http
          .post(url,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({'user_id': int.tryParse(userId ?? '1') ?? 1}))
          .timeout(const Duration(seconds: 12));

      if (resp.statusCode == 200) {
        final jsonData = jsonDecode(resp.body);

        // New response shape:
        // { "status":"success", "count":1, "data":[{ "amount_displayed":"500.00", "next_payment_date":"2025-12-28 00:00:00", ... }] }

        if (jsonData["status"] == "success" && jsonData["data"] is List && (jsonData["data"] as List).isNotEmpty) {
          final first = (jsonData["data"] as List).first;

          setState(() {
            // amount_displayed might be string
            amount = first["amount_displayed"]?.toString() ?? "0";
            // next_payment_date may be a string with datetime
            final np = first["next_payment_date"]?.toString() ?? '';
            nextCycle = np.isNotEmpty ? np.split(' ').first : '';
            isLoading = false;
          });
        } else {
          // no unpaid royalties
          setState(() {
            amount = "0";
            nextCycle = "";
            isLoading = false;
          });
        }
      } else {
        setState(() {
          isLoading = false;
        });
        debugPrint("Error fetching royalty: ${resp.statusCode}");
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      debugPrint("Exception in fetchRoyalty: $e");
    }
  }

  Future<void> fetchRoyaltyStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString("user_id") ?? "1";

    final url = Uri.parse(
      "https://nagpalcholebhature.in/nagpals/franchise/royalty/royalty_status/royalty_status.php?user_id=${userId}",
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        if (jsonData["status"] == "success" && jsonData["data"] != null) {
          final royalty = jsonData["data"];

          setState(() {
            canPay = royalty["can_pay"] ?? 0; // 👈 set can_pay value
          });
        }
      }
    } catch (e) {
      debugPrint("Exception in fetchRoyaltyStatus: $e");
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
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: const [0.0001, 1.0],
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

            const SizedBox(height: 28),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.amber,
                border: Border.all(color: Colors.black45, width: 1),
              ),
              child: const Text(
                "Royalty",
                style: TextStyle(
                  fontSize: 24,
                  fontFamily: "Cera",
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 28),

            Text(
              isLoading ? "Loading..." : "Upcoming Royalty Cycle: $nextCycle",
              style: TextStyle(
                fontSize: 15,
                fontFamily: "Cera",
                color: Colors.lightGreen.shade800,
              ),
            ),

            const SizedBox(height: 28),

            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 240,
                    height: 240,
                    child: CircularProgressIndicator(
                      value: 0.7,
                      strokeWidth: 10,
                      backgroundColor: Colors.grey.shade200,
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(Colors.amber),
                    ),
                  ),
                  Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      color: Colors.yellow.shade100,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 15,
                          spreadRadius: 2,
                          offset: const Offset(4, 4),
                        ),
                        const BoxShadow(
                          color: Colors.black38,
                          blurRadius: 15,
                          spreadRadius: 2,
                          offset: Offset(-4, -4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: isLoading
                          ? const CircularProgressIndicator()
                          : Text(
                              "₹$amount",
                              style: const TextStyle(
                                fontSize: 28,
                                fontFamily: 'Cera',
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                    ),
                  ),
                  Positioned(
                    top: 40,
                    right: 40,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.yellow,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.4),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(8),
                      child: Image.asset("assets/images/roy.png"),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: GestureDetector(
                onTap: canPay == 1 ? payRoyalty : null, // 👈 disable if 0
                child: Container(
                  width: double.infinity,
                  height: 65,
                  decoration: BoxDecoration(
                    color: canPay == 1
                        ? Colors.amber.shade100
                        : Colors.grey.shade400, // 👈 grey if disabled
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
                  child: Center(
                    child: Text(
                      "PAY ROYALTY",
                      style: TextStyle(
                        fontSize: 18,
                        fontFamily: "Cera",
                        color: canPay == 1
                            ? Colors.yellow.shade900
                            : Colors.black38, // 👈 faded if disabled
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
