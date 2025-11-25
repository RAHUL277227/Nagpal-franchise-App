import 'package:flutter/material.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class HelpSupportPage extends StatefulWidget {
  const HelpSupportPage({super.key});

  @override
  State<HelpSupportPage> createState() => _HelpSupportPageState();
}

class _HelpSupportPageState extends State<HelpSupportPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<Map<String, dynamic>> contactList = [];
  List<Map<String, dynamic>> faqList = [];
  bool isContactLoading = true;
  bool isFaqLoading = true;
  bool contactError = false;
  bool faqError = false;

  TextEditingController complaintController = TextEditingController();
  bool isSubmittingComplaint = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    fetchContacts();
    fetchFaqs();
  }

  Future<void> _makePhoneCall(String number) async {
    await FlutterPhoneDirectCaller.callNumber(number);
  }

  /// Fetch Contacts for Phone Tab
  Future<void> fetchContacts() async {
    try {
      final url = Uri.parse(
          "https://nagpalcholebhature.in/nagpals/franchise/contact_us/contact_us_page/contact_us_get/contact_us_get.php");
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData["status"] == "success") {
          setState(() {
            contactList = List<Map<String, dynamic>>.from(jsonData["data"]);
            isContactLoading = false;
          });
        } else {
          setState(() {
            contactError = true;
            isContactLoading = false;
          });
        }
      } else {
        setState(() {
          contactError = true;
          isContactLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        contactError = true;
        isContactLoading = false;
      });
    }
  }

  /// Fetch FAQs for FAQ Tab
  Future<void> fetchFaqs() async {
    try {
      final url = Uri.parse(
          "https://nagpalcholebhature.in/nagpals/franchise/faqs/faqs_get/faqs_get.php");
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData["status"] == "success") {
          setState(() {
            faqList = List<Map<String, dynamic>>.from(jsonData["data"]);
            isFaqLoading = false;
          });
        } else {
          setState(() {
            faqError = true;
            isFaqLoading = false;
          });
        }
      } else {
        setState(() {
          faqError = true;
          isFaqLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        faqError = true;
        isFaqLoading = false;
      });
    }
  }

  /// Submit Complaint
  Future<void> submitComplaint() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString("user_id") ?? "1";
    final message = complaintController.text.trim();
    if (message.isEmpty) return;

    setState(() {
      isSubmittingComplaint = true;
    });

    try {
      final url = Uri.parse(
          "https://nagpalcholebhature.in/nagpals/franchise/contact_us/complaint_page/complaint_insert/complaint_insert.php");

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "FranchiseUserID": userId, // Replace dynamically if needed
          "Message": message,
        }),
      );

      final jsonData = json.decode(response.body);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              jsonData["status"] == "success" ? "Complaint submitted!" : "Failed to submit."),
        ),
      );

      complaintController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error submitting complaint.")),
      );
    } finally {
      setState(() {
        isSubmittingComplaint = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 249, 236, 121),
        elevation: 0,
        centerTitle: true,
        title: Image.asset(
          "assets/images/logo.png",
          fit: BoxFit.cover,
          scale: 6,
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color.fromARGB(255, 249, 236, 121),
              Colors.grey.shade200,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),

            // Modern Rounded TabBar
            Container(
              height: 45,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade800, width: 1),
                borderRadius: BorderRadius.circular(12),
                color: Colors.yellow.shade200,
              ),
              child: TabBar(
                controller: _tabController,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.black,
                indicator: BoxDecoration(
                  color: Colors.amber,
                  borderRadius: BorderRadius.circular(10),
                ),
                dividerColor: Colors.transparent,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14.5,
                ),
                tabs: const [
                  Padding(
                    padding: EdgeInsets.all(6.0),
                    child: Tab(text: "📞 Phone"),
                  ),
                  Padding(
                    padding: EdgeInsets.all(6.0),
                    child: Tab(text: "❓ FAQ"),
                  ),
                  Padding(
                    padding: EdgeInsets.all(6.0),
                    child: Tab(text: "🧾 Complaint"),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // TabBar Views
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // 📞 Phone Tab
                  isContactLoading
                      ? const Center(child: CircularProgressIndicator())
                      : contactError
                          ? const Center(
                              child: Text(
                                "Failed to load contacts 😢",
                                style: TextStyle(fontSize: 16),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: contactList.length,
                              itemBuilder: (context, index) {
                                final contact = contactList[index];
                                return _buildContactCard(
                                  name: contact["Name"] ?? "",
                                  role: contact["Subtitle"] ?? "",
                                  number: contact["Phone"] ?? "",
                                );
                              },
                            ),

                  // ❓ FAQ Tab
                  isFaqLoading
                      ? const Center(child: CircularProgressIndicator())
                      : faqError
                          ? const Center(
                              child: Text(
                                "Failed to load FAQs 😢",
                                style: TextStyle(fontSize: 16),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: faqList.length,
                              itemBuilder: (context, index) {
                                final faq = faqList[index];
                                return _FAQItem(
                                  question: faq["Question"] ?? "",
                                  answer: faq["Answer"] ?? "",
                                );
                              },
                            ),

                  // 🧾 Complaint Tab
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          "Submit a Complaint",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: complaintController,
                          decoration: InputDecoration(
                            hintText: "Enter your issue or feedback here...",
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          maxLines: 4,
                        ),
                        const SizedBox(height: 15),
                        ElevatedButton.icon(
                          onPressed:
                              isSubmittingComplaint ? null : submitComplaint,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          icon: const Icon(Icons.send, color: Colors.white),
                          label: Text(
                            isSubmittingComplaint ? "Submitting..." : "Submit",
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard({
    required String name,
    required String role,
    required String number,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Colors.amber,
          child: Icon(Icons.person, color: Colors.black),
        ),
        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text(role),
        trailing: IconButton(
          icon: const Icon(Icons.call, color: Colors.green, size: 28),
          onPressed: () => _makePhoneCall(number),
        ),
      ),
    );
  }
}

class _FAQItem extends StatelessWidget {
  final String question;
  final String answer;
  const _FAQItem({required this.question, required this.answer});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        title: Text(
          question,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Text(answer),
          ),
        ],
      ),
    );
  }
}
