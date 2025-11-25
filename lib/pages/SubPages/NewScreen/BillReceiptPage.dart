import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:barcode_widget/barcode_widget.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MarketingBillPage extends StatefulWidget {
  final String id;
  const MarketingBillPage({super.key, required this.id});

  @override
  State<MarketingBillPage> createState() => _MarketingBillPageState();
}

class _MarketingBillPageState extends State<MarketingBillPage> {
  bool isLoading = true;
  bool hasError = false;

  List<dynamic> journeyList = [];
  List<dynamic> freeAddOnList = [];
  Map<String, dynamic>? summary;

  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;

  Future<void> fetchBillData() async {
    try {
      final url = Uri.parse(
          "https://nagpalcholebhature.in/nagpals/franchise/services/marketingservices/marketing_service_pay/marketing_service_pay_details/marketing_service_pay_details.php");

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"service_id": widget.id}),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData["status"] == "success") {
          setState(() {
            journeyList =
                jsonData["data"]["MarketingServicesJourneyList"] ?? [];
            freeAddOnList = jsonData["data"]["MarketingServiceFreeAddOn"] ?? [];
            summary = jsonData["data"]["Summary"];
            isLoading = false;
          });
        } else {
          setState(() {
            hasError = true;
            isLoading = false;
          });
        }
      } else {
        setState(() {
          hasError = true;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        hasError = true;
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    fetchBillData();
  }

  void _openPaymentDialog() {
  String paymentId = "";
  bool isSubmitting = false;

  showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          Future<void> _submitPayment() async {
            SharedPreferences prefs = await SharedPreferences.getInstance();
            final userId = prefs.getString("user_id") ?? "1";
            if (_selectedImage == null || paymentId.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Please upload screenshot and enter ID."),
                  backgroundColor: Colors.redAccent,
                ),
              );
              return;
            }

            setModalState(() => isSubmitting = true);

            try {
              var request = http.MultipartRequest(
                "POST",
                Uri.parse(
                    "https://nagpalcholebhature.in/nagpals/franchise/services/marketingservices/marketing_service_payment/marketing_service_payment_insert/marketing_service_payment_insert.php"),
              );

              // 👇 Add your required fields
              request.fields["user_id"] = userId;
              request.fields["service_id"] = widget.id;
              request.fields["uid"] = paymentId;

              // 👇 Attach image
              request.files.add(await http.MultipartFile.fromPath(
                'payment_image',
                _selectedImage!.path,
              ));

              var response = await request.send();
              var resBody = await response.stream.bytesToString();

              if (response.statusCode == 200) {
                var jsonData = jsonDecode(resBody);
                if (jsonData["status"] == "success") {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Payment Submitted Successfully ✅"),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(jsonData["message"] ?? "Failed to submit."),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Server error. Try again later."),
                    backgroundColor: Colors.redAccent,
                  ),
                );
              }
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Error: $e"),
                  backgroundColor: Colors.redAccent,
                ),
              );
            } finally {
              setModalState(() => isSubmitting = false);
            }
          }

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text(
              "Complete Your Payment",
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: "Cera", fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.amber, width: 2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Image.asset(
                      "assets/images/qr.png",
                      width: 180,
                      height: 180,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text("Scan QR to Pay", style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 20),

                  // Upload Screenshot
                  GestureDetector(
                    onTap: () async {
                      final picked = await _picker.pickImage(source: ImageSource.gallery);
                      if (picked != null) {
                        setModalState(() {
                          _selectedImage = File(picked.path);
                        });
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: _selectedImage == null
                          ? const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.upload_file, color: Colors.grey, size: 22),
                                SizedBox(width: 8),
                                Text("Upload Payment Screenshot"),
                              ],
                            )
                          : Column(
                              children: [
                                Image.file(_selectedImage!, height: 140, fit: BoxFit.cover),
                                const SizedBox(height: 6),
                                const Text(
                                  "Screenshot Uploaded ✅",
                                  style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Payment ID Input
                  TextField(
                    decoration: InputDecoration(
                      hintText: "Enter Unique Payment ID",
                      prefixIcon: const Icon(Icons.payment_outlined),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: (value) => paymentId = value,
                  ),
                  const SizedBox(height: 20),

                  // Submit Button
                  ElevatedButton.icon(
                    onPressed: isSubmitting ? null : _submitPayment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber.shade800,
                      minimumSize: const Size(double.infinity, 45),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: isSubmitting
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Icon(Icons.check_circle_outline, color: Colors.white),
                    label: Text(
                      isSubmitting ? "Submitting..." : "Submit Payment",
                      style: const TextStyle(
                        color: Colors.white,
                        fontFamily: "Cera",
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: double.infinity,
        width: double.infinity,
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
        child: SafeArea(
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : hasError
                  ? const Center(
                      child: Text(
                        "Failed to load bill details 😢",
                        style: TextStyle(fontFamily: "Cera", fontSize: 16),
                      ),
                    )
                  : SingleChildScrollView(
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
                          const SizedBox(height: 12),
                          Container(
                            width: 340,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.08),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                              border: Border.all(color: Colors.amber, width: 3),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Header
                                Row(
                                  children: [
                                    Container(
                                      height: 46,
                                      width: 46,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                      ),
                                      child:
                                          Image.asset("assets/images/logo.png"),
                                    ),
                                    const SizedBox(width: 10),
                                    const Expanded(
                                      child: Text(
                                        "Nagpal’s",
                                        style: TextStyle(
                                          fontSize: 17,
                                          fontFamily: "Cera",
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),

                                // Grand Total
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      "Grand Total Value",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontFamily: "Cera",
                                        fontSize: 17,
                                      ),
                                    ),
                                    Text(
                                      "₹${summary?["CombinedValue"] ?? "0"}",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontFamily: "Cera",
                                        fontSize: 17,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),

                                // Bill Items
                                ...journeyList.map(
                                  (item) => _BillItem(
                                    item["name"],
                                    "₹${item["price"]}",
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Divider(
                                    thickness: 1.2, color: Colors.black54),
                                const SizedBox(height: 8),

                                // Free Add-ons
                                ...freeAddOnList.map(
                                  (item) => _BillItemWithFree(
                                    item["name"],
                                    "₹${item["price"]}",
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // Dotted line
                                Row(
                                  children: List.generate(
                                    40,
                                    (index) => Expanded(
                                      child: Container(
                                        color: index.isEven
                                            ? Colors.transparent
                                            : Colors.amber.shade800
                                                .withOpacity(0.7),
                                        height: 2,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),

                                // Payable amount
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      "You Pay Only",
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontFamily: "Cera",
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green,
                                      ),
                                    ),
                                    Text(
                                      "₹${summary?["PayableAmount"] ?? "0"}",
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontFamily: "Cera",
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),

                                // Note
                                const Text(
                                  "⚠️ Limited-time digital offer for early franchise partners only!",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontFamily: "Cera",
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // Pay Now Button
                                ElevatedButton(
                                  onPressed: _openPaymentDialog,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.amber.shade800,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                      horizontal: 30,
                                    ),
                                  ),
                                  child: const Text(
                                    "Pay Now",
                                    style: TextStyle(
                                      fontFamily: "Cera",
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),

                                // Barcode Section
                                const Text(
                                  "Scan to verify your marketing plan details",
                                  style: TextStyle(
                                      color: Colors.grey, fontSize: 12),
                                ),
                                const SizedBox(height: 10),
                                BarcodeWidget(
                                  barcode: Barcode.code128(),
                                  data: "NagpalMarketingPlan1-2025",
                                  width: 200,
                                  height: 60,
                                  drawText: false,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
        ),
      ),
    );
  }
}

/// 🧾 Regular Item Widget
class _BillItem extends StatelessWidget {
  final String title;
  final String amount;
  const _BillItem(this.title, this.amount);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14.5,
                fontFamily: "Cera",
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            amount,
            style: const TextStyle(
              fontSize: 14.5,
              fontFamily: "Cera",
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// 🎁 Item with (FREE)
class _BillItemWithFree extends StatelessWidget {
  final String title;
  final String oldPrice;

  const _BillItemWithFree(this.title, this.oldPrice);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14.5,
                fontFamily: "Cera",
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: "$oldPrice ",
                  style: const TextStyle(
                    color: Colors.red,
                    fontFamily: "Cera",
                    fontSize: 14,
                    decoration: TextDecoration.lineThrough,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const TextSpan(
                  text: "(FREE)",
                  style: TextStyle(
                    color: Colors.green,
                    fontFamily: "Cera",
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
