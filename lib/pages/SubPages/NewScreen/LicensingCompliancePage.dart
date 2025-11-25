import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LicensingCompliancePage extends StatelessWidget {
  const LicensingCompliancePage({super.key});

  @override
  Widget build(BuildContext context) {
    // ✅ This context will always stay valid
    final rootContext = context;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text("Licensing & Compliance Support"),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 249, 236, 121),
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
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(
            children: [
              _SupportCard(
                rootContext: rootContext, // ✅ pass safe context
                title: "FSSAI Renewals",
                description:
                    "Get reminders for upcoming FSSAI renewals and renew your license in one click.",
                icon: Icons.verified_rounded,
                buttonText: "Renew Now",
              ),
              _SupportCard(
                rootContext: rootContext,
                title: "GST / Tax Support",
                description:
                    "Resolve GST or tax-related queries, renewals, and compliance issues easily.",
                icon: Icons.receipt_long_rounded,
                buttonText: "Get Support",
              ),
              _SupportCard(
                rootContext: rootContext,
                title: "Fire License & Health NOC",
                description:
                    "Manage Fire & Health department NOCs with direct helpdesk access from within the app.",
                icon: Icons.local_fire_department_rounded,
                buttonText: "Open Helpdesk",
              ),
              _SupportCard(
                rootContext: rootContext,
                title: "Audit Requests",
                description:
                    "Request a compliance audit for hygiene, safety, and SOP checks.",
                icon: Icons.assignment_turned_in_rounded,
                buttonText: "Request Audit",
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SupportCard extends StatefulWidget {
  final BuildContext rootContext; // ✅ parent context
  final String title;
  final String description;
  final IconData icon;
  final String buttonText;

  const _SupportCard({
    required this.rootContext,
    required this.title,
    required this.description,
    required this.icon,
    required this.buttonText,
  });

  @override
  State<_SupportCard> createState() => _SupportCardState();
}

class _SupportCardState extends State<_SupportCard> {
  bool _isLoading = false;

  Future<void> _submitRequest(String serviceName) async {
    setState(() => _isLoading = true);
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString("user_id") ?? "1";

    try {
      final url = Uri.parse(
          "https://nagpalcholebhature.in/nagpals/franchise/services/licensing_apply/insert/insert.php");

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "used_id": userId,
          "service_name": serviceName,
        }),
      );

      if (!mounted) return;

      setState(() => _isLoading = false);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data["status"] == "success") {
          _showDialog(
            title: "Success ✅",
            message: "Your request has been submitted successfully!",
          );
        } else {
          _showDialog(
            title: "Error ❌",
            message: "Server returned an error, please try again!",
          );
        }
      } else {
        _showDialog(
          title: "Error ❌",
          message: "Request failed. Please check your connection!",
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showDialog(
        title: "Error ❌",
        message: "Something went wrong. Please try again later!",
      );
    }
  }

  void _showConfirmationDialog(String serviceName) {
    showDialog(
      context: widget.rootContext, // ✅ use parent context
      builder: (_) => AlertDialog(
        title: const Text("Confirm Renewal"),
        content:
            Text("Are you sure you want to renew or request '$serviceName'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(widget.rootContext),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(widget.rootContext);
              _submitRequest(serviceName);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
            child: const Text("Yes, Continue"),
          ),
        ],
      ),
    );
  }

  void _showDialog({required String title, required String message}) {
    showDialog(
      context: widget.rootContext, // ✅ always safe now
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(widget.rootContext),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.amber.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black, width: 2),
        boxShadow: const [
          BoxShadow(color: Colors.black, offset: Offset(4, 5), blurRadius: 0),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor:
                    const Color.fromARGB(255, 178, 236, 16).withOpacity(0.15),
                child: Icon(widget.icon, color: Colors.amber.shade900),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            widget.description,
            style: TextStyle(color: Colors.grey.shade700, height: 1.4),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: _isLoading
                ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : ElevatedButton(
                    onPressed: () =>
                        _showConfirmationDialog(widget.title),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                    ),
                    child: Text(
                      widget.buttonText,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.black),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
