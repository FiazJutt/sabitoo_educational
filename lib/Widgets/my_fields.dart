import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MyFields {
  // Text Field
  static Widget textField({
    required TextEditingController controller,
    String? labelText,
    String? hintText,
    String? prefixText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    bool enabled = true,
    bool readOnly = false,
    int? maxLines = 1,
    int? minLines,
    int? maxLength,
    TextInputAction? textInputAction,
    ValueChanged<String>? onChanged,
    VoidCallback? onTap,
    FormFieldValidator<String>? validator,
    List<TextInputFormatter>? inputFormatters,
    FocusNode? focusNode,
    Color? fillColor,
    Color? borderColor,
    Color? focusedBorderColor,
    Color? textColor,
    Color? hintColor,
    double? height,
    double borderRadius = 5,
    EdgeInsets? contentPadding,
  }) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: fillColor ?? Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ?? const Color(0xFFD1D5DB),
          width: 1,
        ),
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        enabled: enabled,
        readOnly: readOnly,
        maxLines: maxLines,
        minLines: minLines,
        maxLength: maxLength,
        textInputAction: textInputAction,
        onChanged: onChanged,
        onTap: onTap,
        validator: validator,
        inputFormatters: inputFormatters,
        focusNode: focusNode,
        textAlignVertical: TextAlignVertical.center,
        style: TextStyle(
          color: textColor ?? Colors.black,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        decoration: InputDecoration(
          labelText: labelText,
          hintText: hintText,
          hintStyle: TextStyle(
            color: hintColor ?? const Color(0xFF9CA3AF),
            fontSize: 14,
          ),
          prefixText: prefixText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          contentPadding:
              contentPadding ??
              const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          counterText: '',
        ),
      ),
    );
  }

  // Dropdown Field
  static Widget dropdownField<T>({
    required T value,
    required List<T> items,
    required ValueChanged<T?> onChanged,
    String? labelText,
    String? hintText,
    String Function(T)? itemLabel,
    Widget? prefixIcon,
    bool enabled = true,
    Color? fillColor,
    Color? borderColor,
    Color? textColor,
    Color? hintColor,
    Color? iconColor,
    double? height,
    double borderRadius = 5,
    EdgeInsets? contentPadding,
  }) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: fillColor ?? Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ?? const Color(0xFFD1D5DB),
          width: 1,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: ButtonTheme(
          alignedDropdown: true,
          child: DropdownButton<T>(
            value: value,
            isExpanded: true,
            icon: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Icon(
                Icons.keyboard_arrow_down,
                color: iconColor ?? Colors.black,
                size: 20,
              ),
            ),
            style: TextStyle(
              color: textColor ?? Colors.black,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
            dropdownColor: fillColor ?? Colors.white,
            hint: hintText != null
                ? Text(
                    hintText,
                    style: TextStyle(
                      color: hintColor ?? const Color(0xFF9CA3AF),
                      fontSize: 14,
                    ),
                  )
                : null,
            items: items.map((T item) {
              return DropdownMenuItem<T>(
                value: item,
                child: Row(
                  children: [
                    if (prefixIcon != null) ...[
                      prefixIcon,
                      const SizedBox(width: 8),
                    ],
                    Text(itemLabel != null ? itemLabel(item) : item.toString()),
                  ],
                ),
              );
            }).toList(),
            onChanged: enabled ? onChanged : null,
          ),
        ),
      ),
    );
  }

  // Text Area (Multi-line Text Field)
  static Widget textArea({
    required TextEditingController controller,
    String? labelText,
    String? hintText,
    int maxLines = 5,
    int? minLines = 3,
    int? maxLength,
    bool enabled = true,
    ValueChanged<String>? onChanged,
    FormFieldValidator<String>? validator,
    Color? fillColor,
    Color? borderColor,
    Color? textColor,
    Color? hintColor,
    double borderRadius = 5,
    EdgeInsets? contentPadding,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: fillColor ?? Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ?? const Color(0xFFD1D5DB),
          width: 1,
        ),
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        minLines: minLines,
        maxLength: maxLength,
        enabled: enabled,
        onChanged: onChanged,
        validator: validator,
        style: TextStyle(
          color: textColor ?? Colors.black,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        decoration: InputDecoration(
          labelText: labelText,
          hintText: hintText,
          hintStyle: TextStyle(
            color: hintColor ?? const Color(0xFF9CA3AF),
            fontSize: 14,
          ),
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          contentPadding: contentPadding ?? const EdgeInsets.all(12),
          counterText: '',
        ),
      ),
    );
  }

  // Password Field
  static Widget passwordField({
    required TextEditingController controller,
    required ValueNotifier<bool> obscureTextNotifier,
    String? labelText,
    String? hintText,
    Widget? prefixIcon,
    ValueChanged<String>? onChanged,
    FormFieldValidator<String>? validator,
    Color? fillColor,
    Color? borderColor,
    Color? textColor,
    Color? hintColor,
    double? height,
    double borderRadius = 5,
  }) {
    return ValueListenableBuilder<bool>(
      valueListenable: obscureTextNotifier,
      builder: (context, obscureText, child) {
        return textField(
          controller: controller,
          labelText: labelText,
          hintText: hintText,
          prefixIcon: prefixIcon,
          suffixIcon: IconButton(
            icon: Icon(
              obscureText ? Icons.visibility_off : Icons.visibility,
              color: const Color(0xFF9CA3AF),
              size: 20,
            ),
            onPressed: () {
              obscureTextNotifier.value = !obscureTextNotifier.value;
            },
          ),
          obscureText: obscureText,
          onChanged: onChanged,
          validator: validator,
          fillColor: fillColor,
          borderColor: borderColor,
          textColor: textColor,
          hintColor: hintColor,
          height: height,
          borderRadius: borderRadius,
        );
      },
    );
  }

  // Search Field
  static Widget searchField({
    required TextEditingController controller,
    String? hintText = 'Search...',
    ValueChanged<String>? onChanged,
    VoidCallback? onClear,
    Color? fillColor,
    Color? borderColor,
    Color? textColor,
    Color? hintColor,
    double? height,
    double borderRadius = 5,
    VoidCallback? onTap,
    required bool enabled,
    Color? backgroundColor,
    FocusNode? focusNode,
  }) {
    return textField(
      controller: controller,
      hintText: hintText,
      prefixIcon: const Icon(Icons.search, color: Color(0xFF9CA3AF), size: 20),
      suffixIcon: controller.text.isNotEmpty
          ? IconButton(
              icon: const Icon(Icons.close, color: Color(0xFF9CA3AF), size: 20),
              onPressed: () {
                controller.clear();
                if (onClear != null) onClear();
              },
            )
          : null,
      onChanged: onChanged,
      onTap: onTap,
      enabled: enabled,
      fillColor: fillColor,
      borderColor: borderColor,
      textColor: textColor,
      hintColor: hintColor,
      height: height,
      borderRadius: borderRadius,
      focusNode: focusNode,
    );
  }
}
