import 'package:flutter/material.dart';
import 'package:sabitoo/Widgets/my_fields.dart';

class SearchBarWidget extends StatelessWidget {
  final String hintText;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final bool enabled;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? hintColor;
  final double borderRadius;
  final FocusNode? focusNode; // Add focusNode parameter

  const SearchBarWidget({
    super.key,
    this.hintText = 'Search Posts, subjects, users...',
    required this.controller,
    this.onChanged,
    this.onTap,
    this.enabled = true,
    this.backgroundColor = const Color(0XFFD9D9D9),
    this.borderColor = const Color(0xFFE5E7EB),
    this.hintColor = const Color(0xFF9CA3AF),
    this.borderRadius = 12.0,
    this.focusNode, // Add focusNode to constructor
  });

  @override
  Widget build(BuildContext context) {
    //# Outer Container
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ?? const Color(0xFFE5E7EB),
          width: 1,
        ),
      ),

      //# Inner Container for the TextField colors and wrap of it
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor ?? const Color(0XFFD9D9D9),
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(
            color: borderColor ?? const Color(0xFFE5E7EB),
            width: 1,
          ),
        ),
        child: MyFields.searchField(
          controller: controller,
          onChanged: onChanged,
          hintText: hintText,
          onTap: onTap,
          enabled: enabled,
          fillColor: backgroundColor, // map to MyFields param
          hintColor: hintColor,
          borderRadius: borderRadius,
          focusNode: focusNode, // Pass focusNode to MyFields
        ),
        // child: TextField(
        //   controller: controller,
        //   onChanged: onChanged,
        //   onTap: onTap,
        //   enabled: enabled,
        //   style: const TextStyle(
        //     color: Colors.black,
        //     fontSize: 14,
        //     fontFamily: 'Roboto',
        //   ),
        //   decoration: InputDecoration(
        //     hintText: hintText,
        //     hintStyle: TextStyle(
        //       color: hintColor,
        //       fontSize: 14,
        //       fontFamily: 'Roboto',
        //       fontWeight: FontWeight.w400,
        //     ),
        //     prefixIcon: Icon(
        //       Icons.search,
        //       color: hintColor,
        //       size: 20,
        //     ),
        //     border: InputBorder.none,
        //     contentPadding: const EdgeInsets.symmetric(
        //       horizontal: 16,
        //       vertical: 12,
        //     ),
        //   ),
        // ),
      ),
    );
  }
}
