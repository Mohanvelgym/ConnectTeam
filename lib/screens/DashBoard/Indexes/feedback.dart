import 'package:ems/common/Snackbar.dart/common_Snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../common/Appbar/common_Appbar.dart';
import '../../../services/api_config.dart';
import '../../../utils/sharedpreferences.dart';

class FeedbackFormScreen extends StatefulWidget {
  const FeedbackFormScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _FeedbackFormScreenState createState() => _FeedbackFormScreenState();
}

class _FeedbackFormScreenState extends State<FeedbackFormScreen> {
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  bool isLoading = false;

  final _formKey = GlobalKey<FormState>();
  

  Future<void> _submitFeedback() async {
    if (_formKey.currentState?.validate() ?? false) {
      var shared = await SharedPreferencesUtility.getUserData();
      String? token = shared["token"];
      print("Token: $token");

      if (token == null || token.isEmpty) {
        ToastHelper.showToast("No token found. Please login again.",
            isSuccess: false);
        return;
      }

      final Map<String, dynamic> feedbackData = {
        "subject": _subjectController.text,
        "message": _contentController.text,
        "emailId": shared["emailId"]
      };

      try {
        setState(() {
          isLoading = true;
        });
        bool success = await ApiService.postFeedback(feedbackData);

        if (success) {
          ToastHelper.showToast("Feedback sent successfully!");
          _subjectController.clear();
          _contentController.clear();
          setState(() {
            isLoading = false;
          });
        } else {
          ToastHelper.showToast("Failed to send feedback.", isSuccess: false);
        }
      } catch (e) {
        print('Error: $e');
        ToastHelper.showToast("Unexpected error: $e", isSuccess: false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.white,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.white),
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: Scaffold(
          backgroundColor: Colors.white,
          appBar: commonAppBar("Feedback", automaticImply: true),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: const Text(
                              "We’d love to hear your thoughts!",
                              style: TextStyle(
                                fontSize: 18,
                                fontFamily: "Nunito",
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Subject Input
                    TextFormField(
                      controller: _subjectController,
                      decoration: InputDecoration(
                        // labelText: 'Subject',
                        hintText: 'Enter the subject of your feedback',
                        hintStyle: TextStyle(fontFamily: "Nunito"),
                        labelStyle: TextStyle(fontFamily: "Nunito"),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        prefixIcon: const Icon(Icons.subject),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a subject';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Content Input
                    TextFormField(
                      controller: _contentController,
                      maxLines: 6,
                      decoration: InputDecoration(
                        // labelText: 'Content',
                        hintText: 'Write your feedback here',hintMaxLines: 3,
                        hintStyle: TextStyle(fontFamily: "Nunito"),
                        labelStyle: TextStyle(fontFamily: "Nunito"),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        prefixIcon: const Icon(Icons.message),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter the content of your feedback';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),

                    // Send Button
                    ElevatedButton.icon(
                      onPressed: isLoading ? null : _submitFeedback,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        backgroundColor: const Color.fromRGBO(249, 49, 6, 1),
                      ),
                      label: isLoading
                          ? Center(
                              child: SizedBox(
                                  width: 12.0,
                                  height: 12.0,
                                  child: CircularProgressIndicator()),
                            )
                          : const Text(
                              'Send Feedback',
                              style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.white,
                                  fontFamily: "Nunito"),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
