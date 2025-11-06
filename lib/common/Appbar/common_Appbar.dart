import 'package:flutter/material.dart';

PreferredSizeWidget commonAppBar(String title,
    {bool report = true, Widget? child, bool automaticImply = false}) {
  return AppBar(
    scrolledUnderElevation: 0,
    automaticallyImplyLeading: automaticImply,
    backgroundColor: Colors.white,
    title: ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        colors: [Color.fromARGB(255, 235, 214, 29), Colors.redAccent],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(bounds),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 25.0,
          fontWeight: FontWeight.bold,
          color: Colors.white, // Needed for ShaderMask
          fontFamily: "Nunito",
        ),
      ),
    ),
    actions: [
      if (!report && child != null)
        child, // Only add child if report is false and child is not null
    ],
  );
}
