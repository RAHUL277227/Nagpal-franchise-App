import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nagpal_b2b_app/widgets/PremiumPlanUi.dart';

class MarketingPlans3DScrollScreen extends StatefulWidget {
  const MarketingPlans3DScrollScreen({super.key});

  @override
  State<MarketingPlans3DScrollScreen> createState() =>
      _MarketingPlans3DScrollScreenState();
}

class _MarketingPlans3DScrollScreenState
    extends State<MarketingPlans3DScrollScreen>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController(
    viewportFraction: 0.75,
    initialPage: 0,
  );

  int selectedIndex = 0;
  double currentPage = 0.0;
  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;

  // ✅ Tabs
  final List<String> sideTabs = ["Premium Plans", "All Plans"];
  final List<IconData> sideIcons = [
    Icons.workspace_premium_rounded,
    Icons.apps_rounded,
  ];

  // ✅ API Data
  List<dynamic> fetchedPlans = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      setState(() {
        currentPage = _pageController.page!;
      });
    });
    _fetchPlans();
  }

  Future<void> _fetchPlans() async {
    try {
      final response = await http.get(Uri.parse(
          "https://nagpalcholebhature.in/nagpals/franchise/services/marketingservices/marketing_service_journey/marketing_services_journey_get/marketing_services_journey_get.php"));
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData["status"] == "success") {
          setState(() {
            fetchedPlans = jsonData["data"];
            isLoading = false;
          });
        }
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("Error fetching plans: $e");
      setState(() => isLoading = false);
    }
  }

  Widget _buildAllPlansUI(double hg, double wg) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.amber),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: fetchedPlans.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 1,
        childAspectRatio: 0.9,
      ),
      itemBuilder: (context, index) {
        final plan = fetchedPlans[index];

        return Center(
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    "assets/images/bg6.png",
                    height: double.infinity,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withOpacity(0.65),
                        Colors.black.withOpacity(0.25),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(18.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.orangeAccent.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          "Exclusive Plan",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        plan["name"] ?? "",
                        style: TextStyle(
                          color: Colors.grey.shade200,
                          fontSize: wg * 0.05,
                          fontFamily: 'cera',
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "₹${plan["journey_price"] ?? ""}",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 17,
                          fontFamily: 'cera',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: () => _showPlanBottomSheet(plan),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.2),
                            ),
                          ),
                          child: const Text(
                            "View Details",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showPlanBottomSheet(Map<String, dynamic> plan) {
    final List<dynamic> descriptionPoints = plan["description_points"] ?? [];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 60,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  plan["name"] ?? "",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                ...descriptionPoints.map((point) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("• ",
                            style:
                                TextStyle(fontSize: 16, color: Colors.black87)),
                        Expanded(
                          child: Text(
                            point.toString(),
                            style: const TextStyle(
                              fontSize: 15,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                const SizedBox(height: 20),
                Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    "₹${plan["journey_price"] ?? ""}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _openPaymentDialog(plan["id"].toString());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber.shade900,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: const Text(
                      "Apply Now",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ✅ Payment Dialog Function
  void _openPaymentDialog(String serviceId) {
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
                    content:
                        Text("Please upload screenshot and enter Payment ID."),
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
                      "https://nagpalcholebhature.in/nagpals/franchise/services/marketingservices/marketing_service_other_plan_payment/marketing_service_payment_insert/marketing_service_payment_insert.php"),
                );

                request.fields["user_id"] = userId;
                request.fields["services_id"] = serviceId;
                request.fields["uid"] = paymentId;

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
                        content:
                            Text(jsonData["message"] ?? "Failed to submit."),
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
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              title: const Text(
                "Complete Your Payment",
                textAlign: TextAlign.center,
                style:
                    TextStyle(fontFamily: "Cera", fontWeight: FontWeight.bold),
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
                    const Text("Scan QR to Pay",
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 20),

                    // ✅ Upload Screenshot
                    GestureDetector(
                      onTap: () async {
                        final picked = await _picker.pickImage(
                            source: ImageSource.gallery);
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
                                  Icon(Icons.upload_file,
                                      color: Colors.grey, size: 22),
                                  SizedBox(width: 8),
                                  Text("Upload Payment Screenshot"),
                                ],
                              )
                            : Column(
                                children: [
                                  Image.file(_selectedImage!,
                                      height: 140, fit: BoxFit.cover),
                                  const SizedBox(height: 6),
                                  const Text(
                                    "Screenshot Uploaded ✅",
                                    style: TextStyle(
                                        color: Colors.green,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // ✅ Payment ID Input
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

                    // ✅ Submit Button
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
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2),
                            )
                          : const Icon(Icons.check_circle_outline,
                              color: Colors.white),
                      label: Text(
                        isSubmitting
                            ? "Submitting..."
                            : "Submit Payment",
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
    double width = MediaQuery.sizeOf(context).width;
    double height = MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Row(
          children: [
            // ✅ Side Tabs
            Container(
              width: 90,
              color: Colors.transparent,
              child: ListView.builder(
                itemCount: sideTabs.length,
                itemBuilder: (context, index) {
                  final isSelected = selectedIndex == index;
                  return GestureDetector(
                    onTap: () => setState(() => selectedIndex = index),
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.yellow.shade100
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: isSelected
                            ? Border.all(color: Colors.amber, width: 2)
                            : null,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            sideIcons[index],
                            size: 28,
                            color: isSelected
                                ? Colors.amber.shade900
                                : Colors.grey.shade600,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            sideTabs[index],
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

            // ✅ Page Content
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: selectedIndex == 0
                    ? const MarketingPlansScreen()
                    : _buildAllPlansUI(height, width),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
