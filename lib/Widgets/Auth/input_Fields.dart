import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class InputFields extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final bool isPassword;
  final IconData? icon;
  final bool isNumeric; // Added for numeric input

  const InputFields({
    Key? key,
    required this.controller,
    required this.hintText,
    this.isPassword = false,
    this.isNumeric = false, // Default to false
    this.icon,
  }) : super(key: key);

  @override
  State<InputFields> createState() => _InputFieldsState();
}

class _InputFieldsState extends State<InputFields> {
  // Colors pulled from the Figma JSON
  static const _borderColor = Color(0xFFD1D5DB); // stroke
  static const _hintColor = Color(0xFF9CA3AF);   // hint text

  bool _obscureText = true;

  @override
  void initState() {
    super.initState();
    // Initialize obscureText based on whether this is a password field
    _obscureText = widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {

    return Container(
      height: 39,
      child: TextField(
        controller: widget.controller,
        obscureText: widget.isPassword ? _obscureText : false,
        style: TextStyle(
          color: Color(0xFF000000),
        ),


        // Conditionally set keyboardType and inputFormatters
        keyboardType: widget.isNumeric ? TextInputType.phone : TextInputType.text,
        // inputFormatters: widget.isNumeric? [FilteringTextInputFormatter.digitsOnly]: null,
        // keyboardType: widget.isNumeric || widget.isPhoneNumber ? TextInputType.phone : TextInputType.text,
        // inputFormatters: widget.isNumeric && !widget.isPhoneNumber? [FilteringTextInputFormatter.digitsOnly]: null,


        decoration: InputDecoration(
          prefixIcon: widget.icon != null
              ? Icon(
            widget.icon,
            color: _hintColor,
            size: 16,
          )
              : null,

          hintText: widget.hintText,
          hintStyle: const TextStyle(
            color: _hintColor, // Gray color matching design
            fontSize: 13,
            fontFamily: 'Roboto',
            fontWeight: FontWeight.w400,
          ),
          filled: true,
          fillColor: Colors.white,

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide: const BorderSide(
              color: _borderColor, // Light gray border
              width: 1,
            ),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide: const BorderSide(
              color: _hintColor, // Same border color when focused
              width: 1,
            ),
          ),

          // Add suffix icon only for password fields
          suffixIcon: widget.isPassword
              ? IconButton(
            icon: Icon(
              _obscureText ? Icons.visibility_off : Icons.visibility,
              color: _hintColor,
              size: 16,
            ),
            onPressed: () {
              setState(() {
                _obscureText = !_obscureText;
              });
            },
          )
              : null,

          contentPadding: const EdgeInsets.symmetric(
            vertical: 11,
            horizontal: 13,
          ),

          // Remove default borders
          border: InputBorder.none,
          errorBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
        ),
      ),
    );
  }
}