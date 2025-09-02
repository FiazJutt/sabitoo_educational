import 'package:flutter/material.dart';

void showToast(
    BuildContext context,
    String message, {
      String type = 'info',
      Duration duration = const Duration(seconds: 2),
      bool stayVisible = false,  // New parameter for processing messages
    }) {

  // Clear any existing toast before showing new one
  ScaffoldMessenger.of(context).clearSnackBars();

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
          message,
          style: TextStyle(
                    color: Color(0xFFEB2535),
                    fontFamily: 'Roboto',
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  )
      ),
      backgroundColor: Colors.white,
      duration: stayVisible ? const Duration(days: 1) : duration,  // Long duration if stayVisible
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
      margin: const EdgeInsets.only(bottom: 80, left: 40, right: 40),
    ),
  );
}
