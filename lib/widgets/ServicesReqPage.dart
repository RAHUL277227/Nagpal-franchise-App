import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ServicesPart extends StatefulWidget {
  @override
  _ServicesPartState createState() => _ServicesPartState();
}

class _ServicesPartState extends State<ServicesPart> {
  List<dynamic> categories = [];
  String? selectedCategory;
  int? selectedCategoryId;

  final TextEditingController messageController = TextEditingController();
  File? pickedFile; // photo/video file

  @override
  void initState() {
    super.initState();
    fetchCategories();
  }

  Future<void> fetchCategories() async {
    final url = Uri.parse(
      "https://nagpalcholebhature.in/nagpals/franchise/services/servicesrequest/services_request_category/show_all/show_all.php",
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          categories = data["data"];
          if (categories.isNotEmpty) {
            selectedCategory = categories.first["service_category"];
            selectedCategoryId = categories.first["category_id"];
          }
        });
      } else {
        throw Exception("Failed to load categories");
      }
    } catch (e) {
      print("Error fetching categories: $e");
    }
  }

  Future<void> pickMedia() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
    ); // you can also use pickVideo
    if (picked != null) {
      setState(() {
        pickedFile = File(picked.path);
      });
    }
  }

  Future<void> submitRequest() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString("user_id") ?? "1";
    if (pickedFile == null ||
        selectedCategoryId == null ||
        messageController.text.isEmpty) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        animType: AnimType.rightSlide,
        title: "Error",
        desc:
            "Please upload a photo/video, select a service and enter message.",
        btnOkOnPress: () {},
      ).show();
      return;
    }

    final url = Uri.parse(
      "https://nagpalcholebhature.in/nagpals/franchise/services/servicesrequest/services_request_form/apply/apply.php",
    );

    var request = http.MultipartRequest("POST", url);
    request.fields["franchise_user_id"] = userId.toString();
    request.fields["services_category_id"] = selectedCategoryId.toString();
    request.fields["services_message"] = messageController.text;

    request.files.add(
      await http.MultipartFile.fromPath("services_media", pickedFile!.path),
    );

    final response = await request.send();

    if (response.statusCode == 200) {
      final respStr = await response.stream.bytesToString();
      final data = jsonDecode(respStr);

      if (data["status"] == "success") {
        AwesomeDialog(
          context: context,
          dialogType: DialogType.success,
          animType: AnimType.rightSlide,
          title: "Success",
          desc: data["message"],
          btnOkOnPress: () {},
        ).show();
        messageController.clear();
        setState(() {
          pickedFile = null;
        });
      }
    } else {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        animType: AnimType.rightSlide,
        title: "Error",
        desc: "Failed to submit request",
        btnOkOnPress: () {},
      ).show();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 12),
          // Title (unchanged)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              "⫘ S e r i v e s   R e q u e s t ⫘",
              style: TextStyle(
                color: Colors.grey.shade900,
                fontFamily: 'cera',
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // Upload box (tap to pick)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.yellow.shade100,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Upload Photo/Video",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: pickMedia,
                    child: Container(
                      height: 100,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.amber.shade100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey),
                      ),
                      child: pickedFile != null
                          ? (pickedFile!.path.endsWith(".mp4") ||
                                    pickedFile!.path.endsWith(".mov"))
                                ? Center(
                                    child: Icon(
                                      Icons.videocam,
                                      size: 40,
                                      color: Colors.black,
                                    ),
                                  )
                                : Image.file(pickedFile!, fit: BoxFit.cover)
                          : const Center(child: Text("Tap to upload")),
                    ),
                  ),
                  const SizedBox(height: 20),

                  const Text(
                    "Select Services",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),

                  DropdownButtonFormField<String>(
                    value: selectedCategory,
                    items: categories
                        .map<DropdownMenuItem<String>>(
                          (cat) => DropdownMenuItem<String>(
                            value: cat["service_category"] as String,
                            child: Text(cat["service_category"] as String),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedCategory = value;
                        // find the category id by matching service_category
                        selectedCategoryId = categories.firstWhere(
                          (cat) => cat["service_category"] == value,
                        )["category_id"];
                      });
                    },
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.amber.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    "Request Message",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: messageController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.amber.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      hintText: "Write your request here...",
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Submit button
                  GestureDetector(
                    onTap: submitRequest,
                    child: Container(
                      width: double.infinity,
                      height: 65,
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
                      child: Center(
                        child: Text(
                          "SUBMIT",
                          style: TextStyle(
                            fontSize: 22,
                            fontFamily: "Cera",
                            fontWeight: FontWeight.bold,
                            color: Colors.yellow.shade900,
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
