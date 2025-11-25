import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class WalletCard extends StatefulWidget {
  const WalletCard({super.key});

  @override
  State<WalletCard> createState() => _WalletCardState();
}

class _WalletCardState extends State<WalletCard> {
  String? _balance; 
  bool _isLoading = true; 
  late Razorpay _razorpay;

  @override
  void initState() {
    super.initState();
    _loadWallet(); // fetch balance
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  Future<void> _loadWallet() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString("user_id") ?? "1";
    final url = Uri.parse(
      "https://nagpalcholebhature.in/nagpals/franchise/wallet/show_wallet/show_wallet.php",
    );

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"user_id": userId}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        setState(() {
          _balance = (data['data'] != null && data['data']['balance'] != null)
              ? data['data']['balance'].toString()
              : "0";
          _isLoading = false;
        });
      } else {
        setState(() {
          _balance = "0";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _balance = "0";
        _isLoading = false;
      });
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    // Add money to wallet after successful payment
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString("user_id") ?? "1";

    final url = Uri.parse(
      "https://nagpalcholebhature.in/nagpals/franchise/wallet/add_money/add_money.php",
    );

    await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"user_id": userId, "amount": _currentAmount}),
    );

    _loadWallet(); // refresh wallet balance
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Payment Successful! Wallet updated.")),
    );
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Payment Failed. Try again.")),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("External Wallet Selected: ${response.walletName}")),
    );
  }

  double _currentAmount = 0;

  Future<void> _addMoneyDialog() async {
    TextEditingController amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Add Money"),
          content: TextField(
            controller: amountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Enter Amount",
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                final amount = double.tryParse(amountController.text.trim());
                if (amount == null || amount <= 0) return;

                _currentAmount = amount;
                Navigator.pop(context);
                _openRazorpayCheckout(amount);
              },
              child: const Text("Pay"),
            ),
          ],
        );
      },
    );
  }

  void _openRazorpayCheckout(double amount) {
    var options = {
      'key': 'rzp_test_RTJFPnVRVfUhS1',
      'amount': (amount * 100).toInt(), // amount in paise
      'name': 'Nagpal Wallet',
      'description': 'Add money to wallet',
      'prefill': {
        'contact': '',
        'email': '',
      },
      'external': {
        'wallets': ['paytm']
      }
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Error opening Razorpay: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.sizeOf(context).width;
    double height = MediaQuery.sizeOf(context).height;
    return Container(
      height: height * 0.22,
      width: width * 0.85,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.lightGreen.shade100,
        border: Border.all(color: Colors.grey.shade400, width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Total Balance',
                    style: TextStyle(
                      fontSize: 17,
                      fontFamily: "Cera",
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  _isLoading
                      ? const Text(
                          "Loading...",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                          ),
                        )
                      : Text(
                          "₹$_balance",
                          style: const TextStyle(
                            fontSize: 26,
                            fontFamily: "Cera",
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: _addMoneyDialog,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.yellow.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.amber),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Text(
                            'Add Money',
                            style: TextStyle(
                              fontFamily: "Cera",
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(Icons.add, size: 18, color: Colors.amber),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFF3B1D38),
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 20,
                    left: -30,
                    child: Column(
                      children: List.generate(3, (index) {
                        return Transform.rotate(
                          angle: 0.05 * index,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            height: 40,
                            width: 80,
                            decoration: BoxDecoration(
                              color: Colors.green.shade200,
                              border: Border.all(
                                color: Colors.green.shade700,
                                width: 1,
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.currency_rupee,
                                size: 20,
                                color: Colors.green,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  ...[
                    const Offset(10, 15),
                    const Offset(35, 60),
                    const Offset(20, 100),
                    const Offset(50, 40),
                    const Offset(90, 85),
                  ].map(
                    (pos) => Positioned(
                      top: pos.dy,
                      right: pos.dx,
                      child: Container(
                        height: 20,
                        width: 20,
                        decoration: BoxDecoration(
                          color: Colors.amber.shade400,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.amber.shade700,
                            width: 1,
                          ),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.currency_rupee,
                            size: 12,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
