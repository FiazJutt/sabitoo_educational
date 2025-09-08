import 'package:flutter/material.dart';

class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final double width;
  final double height;
  final Color backgroundColor;
  final Color disabledColor;
  final Color loadingColor;
  final BorderRadiusGeometry borderRadius;
  final TextStyle? textStyle;
  final bool isLoading;
  final Widget? trailingIcon;

  const PrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.width = 250,
    this.height = 45,
    this.backgroundColor = const Color(0xFF2563EB),
    this.disabledColor = const Color(0xFF92AEF2),
    this.loadingColor = const Color(0x802563EB),
    this.borderRadius = const BorderRadius.all(Radius.circular(10)),
    this.textStyle,
    this.isLoading = false,
    this.trailingIcon,
  });

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = onPressed != null;
    final Color resolvedColor = !isEnabled
        ? disabledColor
        : (isLoading ? loadingColor : backgroundColor);

    return Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000), // 25% black
            offset: Offset(0, 2),
            blurRadius: 11,
            spreadRadius: 0,
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: resolvedColor,
          minimumSize: Size(width, height),
          shape: RoundedRectangleBorder(borderRadius: borderRadius),
        ),
        child: _buildChild(),
      ),
    );
  }

  Widget _buildChild() {
    final TextStyle resolvedTextStyle =
        textStyle ??
        const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontFamily: 'Roboto',
          fontWeight: FontWeight.bold,
        );

    if (isLoading) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 13,
            height: 13,
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2,
            ),
          ),
          const SizedBox(width: 10),
          Text(text, style: resolvedTextStyle),
        ],
      );
    }

    if (trailingIcon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, style: resolvedTextStyle),
          const SizedBox(width: 8),
          trailingIcon!,
        ],
      );
    }

    return Text(text, style: resolvedTextStyle);
  }
}
