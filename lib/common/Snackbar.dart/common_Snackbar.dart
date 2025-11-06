import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter/material.dart';

class ToastHelper {
  static void showToast(String message, {bool isSuccess = true, bool isWarning = false}) {
    Color backgroundColor;

    if (isWarning) {
      backgroundColor = Colors.orange.shade300; // Yellow alert
    } else {
      backgroundColor = isSuccess ? Colors.greenAccent : Colors.redAccent.shade100;
    }

    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: backgroundColor,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }
}
