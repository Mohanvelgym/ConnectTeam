import 'package:ems/common/Snackbar.dart/common_Snackbar.dart';
import 'package:ems/services/api_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ForgotPasswordScreen extends StatefulWidget {
  @override
  _ForgotPasswordScreenState createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isSendingOtp = false;

  List<TextEditingController> _otpControllers =
      List.generate(6, (index) => TextEditingController());

  bool _otpSent = false;
  bool _otpVerified = false;
  String? _resetToken;

  Future<void> _sendOtp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSendingOtp = true;
    });

    String email = _emailController.text.trim();
    try {
      bool success = await ApiService.forgotPassword(email);
      print("🔍 OTP API Response: $success");

      if (success) {
        setState(() {
          _otpSent = true;
        });
        ToastHelper.showToast("OTP sent successfully!");
      } else {
        ToastHelper.showToast("Failed to send OTP.", isSuccess: false);
      }
    } catch (e) {
      print("❌ Error: $e"); // Print error
      ToastHelper.showToast("Error: $e", isSuccess: false);
    } finally {
      setState(() {
        _isSendingOtp = false;
      });
    }
  }

  Future<void> _verifyOtp() async {
    String email = _emailController.text.trim();
    String otp = _otpControllers.map((controller) => controller.text).join();

    if (otp.length != 6 || int.tryParse(otp) == null) {
      ToastHelper.showToast("Enter a valid 6-digit OTP", isSuccess: false);
      return;
    }

    try {
      var response = await ApiService.verifyOtp(email, int.parse(otp));
      print("response OTPPPPPPPPPP Verify OTP : $response");
      if (response["status"] == 200) {
        setState(() {
          _resetToken = response["reset_token"];
          _otpVerified = true;
          _otpSent = false;
          _emailController.clear();
          _otpControllers.forEach((controller) => controller.clear());
        });
        ToastHelper.showToast("OTP Verified Successfully!");
      } else {
        ToastHelper.showToast("Invalid OTP. Try again.", isSuccess: false);
      }
    } catch (e) {
      ToastHelper.showToast("Error: $e", isSuccess: false);
    }
  }

  Future<void> _resetPassword() async {
    if (_passwordController.text != _confirmPasswordController.text) {
      ToastHelper.showToast("Passwords do not match", isSuccess: false);
      return;
    }

    if (_passwordController.text.length < 6) {
      ToastHelper.showToast("Password must be at least 6 characters long",
          isSuccess: false);
      return;
    }

    try {
      var response = await ApiService.resetPassword(
          _resetToken!, _passwordController.text);
      if (response != null && response["code"] == 200) {
        ToastHelper.showToast("Password Updated Successfully!");
        Navigator.pop(context);
      } else {
        ToastHelper.showToast("Failed to update password.", isSuccess: false);
      }
    } catch (e) {
      ToastHelper.showToast("Error: $e", isSuccess: false);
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
          appBar: AppBar(
              title: const Text(
            "Forgot Password",
            style: TextStyle(
              fontFamily: "Nunito",
            ),
          )),
          body: SingleChildScrollView(
            child: Padding(
              // height: double.infinity,
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      // color: Colors.green,
                      height: 300,
                      width: double.infinity,
                      child: Image.asset(
                        "assets/images/EMS.png",
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
                    ),
                    SizedBox(height: MediaQuery.of(context).size.height * 0.02),
                    if (!_otpSent && !_otpVerified) ...[
                      const Text(
                        "Enter your email to receive an OTP",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontFamily: "Nunito",
                            fontWeight: FontWeight.w700,
                            fontSize: 20.0),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _emailController,
                        decoration: const InputDecoration(
                          // labelText: 'User Name',
                          prefixIcon: Icon(Icons.email),
                          border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(15))),
                          hintText: 'Enter your email',
                        ),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _isSendingOtp ? null : _sendOtp,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromRGBO(249, 49, 6, 1),
                          padding: const EdgeInsets.symmetric(vertical: 15.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15.0),
                          ),
                          minimumSize: Size(double.infinity, 50), // Full width
                        ),
                        child: const Text(
                          "Send OTP",
                          style: TextStyle(
                            fontSize: 16.0,
                            color: Colors.white,
                            fontFamily: "Nunito",
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                    if (_otpSent && !_otpVerified) ...[
                      const Text(
                        "Enter OTP",
                        style: TextStyle(
                            fontFamily: "Nunito",
                            fontWeight: FontWeight.w700,
                            fontSize: 20.0),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(6, (index) {
                          return SizedBox(
                            width: 40,
                            child: TextField(
                              controller: _otpControllers[index],
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              maxLength: 1,
                              decoration: const InputDecoration(
                                counterText: "",
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (value) {
                                if (value.isNotEmpty && index < 5) {
                                  FocusScope.of(context).nextFocus();
                                } else if (value.isEmpty && index > 0) {
                                  FocusScope.of(context).previousFocus();
                                }
                              },
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _verifyOtp,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromRGBO(249, 49, 6, 1),
                          padding: const EdgeInsets.symmetric(vertical: 15.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15.0),
                          ),
                          minimumSize: Size(double.infinity, 50), // Full width
                        ),
                        child: const Text(
                          "Verify OTP",
                          style: TextStyle(
                            fontSize: 16.0,
                            color: Colors.white,
                            fontFamily: "Nunito",
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                    if (_otpVerified) ...[
                      const Text(
                        "Enter New Password",
                        style: TextStyle(
                            fontFamily: "Nunito",
                            fontWeight: FontWeight.w700,
                            fontSize: 20.0),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _passwordController,
                        decoration: const InputDecoration(
                          // labelText: 'New Password',
                          prefixIcon: Icon(Icons.lock),
                          border: OutlineInputBorder(),
                        ),
                        obscureText: true,
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _confirmPasswordController,
                        decoration: const InputDecoration(
                          // labelText: 'Confirm Password',
                          prefixIcon: Icon(Icons.lock),
                          border: OutlineInputBorder(),
                        ),
                        obscureText: true,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _resetPassword,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromRGBO(249, 49, 6, 1),
                          padding: const EdgeInsets.symmetric(vertical: 15.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15.0),
                          ),
                          minimumSize: Size(double.infinity, 50), // Full width
                        ),
                        child: const Text(
                          "Reset Password",
                          style: TextStyle(
                            fontSize: 16.0,
                            fontFamily: "Nunito",
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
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
