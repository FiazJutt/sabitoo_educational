import 'package:flutter/material.dart';

import 'primary_button.dart';

/// Centralized buttons: exposes `PrimaryButton` and an icon+text button.
class MyButtons {
  const MyButtons._();

  /// Re-export helper for primary button to keep a consistent import point.
  static Widget primaryButton({
    required String text,
    required VoidCallback? onPressed,
    double width = 250,
    double height = 45,
    Color backgroundColor = const Color(0xFF2563EB),
    Color loadingColor = const Color(0x802563EB),
    BorderRadiusGeometry borderRadius = const BorderRadius.all(Radius.circular(10)),
    TextStyle? textStyle,
    bool isLoading = false,
    Widget? trailingIcon,
  }) {
    return PrimaryButton(
      text: text,
      onPressed: onPressed,
      width: width,
      height: height,
      backgroundColor: backgroundColor,
      loadingColor: loadingColor,
      borderRadius: borderRadius,
      textStyle: textStyle,
      isLoading: isLoading,
      trailingIcon: trailingIcon,
    );
  }

  /// Button with an icon and text. Always centers its content.
  static Widget iconButton({
    required String text,
    required IconData icon,
    required VoidCallback? onPressed,
    double width = 250,
    double height = 45,
    Color backgroundColor = const Color(0xFF2563EB),
    Color iconColor = Colors.white,
    Color textColor = Colors.white,
    BorderRadiusGeometry borderRadius = const BorderRadius.all(Radius.circular(10)),
    TextStyle? textStyle,
    double spacing = 8,
    required bool isLoading,
  }) {
    final TextStyle resolvedTextStyle = textStyle ?? const TextStyle(
      color: Colors.white,
      fontSize: 13,
      fontFamily: 'Roboto',
      fontWeight: FontWeight.bold,
    );

    return Align(
      alignment: Alignment.center,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          boxShadow: const [
            BoxShadow(
              color: Color(0x40000000),
              offset: Offset(0, 2),
              blurRadius: 11,
              spreadRadius: 0,
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: backgroundColor,
            minimumSize: Size(width, height),
            shape: RoundedRectangleBorder(borderRadius: borderRadius),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: iconColor, size: 18),
              SizedBox(width: spacing),
              Text(text, style: resolvedTextStyle.copyWith(color: textColor)),
            ],
          ),
        ),
      ),
    );
  }
}




