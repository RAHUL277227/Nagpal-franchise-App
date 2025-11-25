import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({Key? key}) : super(key: key);

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  int _rating = 0;
  bool _submitting = false;
  final TextEditingController _commentController = TextEditingController();
  String? _userId;

  static const String _feedbackUrl =
      "https://nagpalcholebhature.in/nagpals/franchise/rate_us/create_rating/create_rating.php";

  @override
  void initState() {
    super.initState();
    _loadUserId();
  }

  Future<void> _loadUserId() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userId = prefs.getString("user_id") ?? "1"; // fallback
    });
  }

  Future<void> _submitFeedback() async {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select a rating"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (_commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please write a comment"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (_userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("User not found. Please login again."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _submitting = true;
    });

    try {
      final body = {
        "user_id": int.tryParse(_userId!) ?? _userId,
        "rating": _rating,
        "comment": _commentController.text.trim(),
      };

      final res = await http
          .post(
            Uri.parse(_feedbackUrl),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 12));

      if (!mounted) return;

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded is Map && decoded["status"] == "success") {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Thanks for your feedback!"),
              backgroundColor: Colors.green,
            ),
          );
          setState(() {
            _rating = 0;
            _commentController.clear();
          });
        } else {
          final msg =
              (decoded is Map && decoded["message"] != null) ? decoded["message"].toString() : "Failed to submit feedback";
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(msg),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Server error: ${res.statusCode}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Network error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
  }

  Widget _buildStarRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        final starIndex = index + 1;
        final isFilled = starIndex <= _rating;
        return IconButton(
          onPressed: () {
            setState(() {
              _rating = starIndex;
            });
          },
          icon: Icon(
            Icons.star,
            size: 32,
            color: isFilled ? Colors.amber.shade700 : Colors.grey.shade400,
          ),
        );
      }),
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = const Color(0xFFFFC107);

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
            stops: const [0.0001, 1.0],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.black, width: 1.5),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black,
                        offset: Offset(2.5, 3),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: const Text(
                    "Rate Your Experience",
                    style: TextStyle(
                      fontSize: 20,
                      fontFamily: "Cera",
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Emoji / icon
                Icon(
                  Icons.emoji_food_beverage_outlined,
                  size: 60,
                  color: Colors.orange.shade800,
                ),
                const SizedBox(height: 12),
                Text(
                  "How was your experience\nwith Nagpal Franchise App",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: "Cera",
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 24),

                // Stars
                _buildStarRow(),
                const SizedBox(height: 8),
                Text(
                  _rating == 0
                      ? "Tap to rate"
                      : "You rated $_rating star${_rating > 1 ? 's' : ''}",
                  style: TextStyle(
                    fontFamily: "Cera",
                    color: Colors.grey.shade700,
                  ),
                ),

                const SizedBox(height: 24),

                // Comment box
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Write your feedback",
                    style: TextStyle(
                      fontFamily: "Cera",
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.black, width: 1.2),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black,
                        offset: Offset(2, 2.5),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _commentController,
                    maxLines: 5,
                    minLines: 3,
                    style: const TextStyle(
                      fontFamily: "Cera",
                      fontSize: 15,
                    ),
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.all(12),
                      hintText: "Tell us what you liked, or what we can improve...",
                      hintStyle: TextStyle(
                        color: Colors.grey.shade500,
                        fontFamily: "Cera",
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _submitting ? null : _submitFeedback,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(color: Colors.black, width: 1.5),
                      ),
                      elevation: 4,
                    ),
                    child: _submitting
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.3,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.black),
                            ),
                          )
                        : const Text(
                            "SUBMIT FEEDBACK",
                            style: TextStyle(
                              fontFamily: "Cera",
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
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
