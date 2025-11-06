import 'package:ems/common/Snackbar.dart/common_Snackbar.dart';
import 'package:ems/screens/DashBoard/dashboardMain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class FlashScreen extends StatefulWidget {
  const FlashScreen({Key? key}) : super(key: key);

  @override
  _FlashScreenState createState() => _FlashScreenState();
}

class _FlashScreenState extends State<FlashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToDashboard();
  }

  void _navigateToDashboard() async {
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const DashBoard()),
    );
    ToastHelper.showToast("Login Successful");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              "assets/images/scs_svg.svg",
              width: 150,
              errorBuilder: (context, error, stackTrace) {
                return const Text("Image not found",
                    style: TextStyle(color: Colors.red));
              },
            ),
            const SizedBox(height: 20),
            const Text(
              "Loading...",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
