import 'package:flutter/material.dart';

class EmptyPlaceholderWidget extends StatelessWidget {
  final String? text;
  final IconData? icon;
  final String? imagePath;
  final double? iconSize;
  final Color? iconColor;
  final Color? textColor;
  final double? textSize;
  final FontWeight? textWeight;
  final EdgeInsets? padding;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;

  const EmptyPlaceholderWidget({
    super.key,
    this.text,
    this.icon,
    this.imagePath,
    this.iconSize = 80.0,
    this.iconColor = const Color(0xFF9CA3AF),
    this.textColor = const Color(0xFF9CA3AF),
    this.textSize = 16.0,
    this.textWeight = FontWeight.w400,
    this.padding = const EdgeInsets.all(20.0),
    this.mainAxisAlignment = MainAxisAlignment.center,
    this.crossAxisAlignment = CrossAxisAlignment.center,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding!,
      child: Center(
        child: Column(
          mainAxisAlignment: mainAxisAlignment,
          crossAxisAlignment: crossAxisAlignment,
          children: [
            // Icon or Image
            if (icon != null)
              Icon(
                icon,
                size: iconSize,
                color: iconColor,
              )
            else if (imagePath != null)
              Image.asset(
                imagePath!,
                width: iconSize,
                height: iconSize,
                color: iconColor,
              ),

            // Spacing between icon and text
            if ((icon != null || imagePath != null) && text != null)
              const SizedBox(height: 16),

            // Text
            if (text != null)
              Text(
                text!,
                style: TextStyle(
                  color: textColor,
                  fontSize: textSize,
                  fontWeight: textWeight,
                  fontFamily: 'Roboto',
                ),
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
    );
  }
}
