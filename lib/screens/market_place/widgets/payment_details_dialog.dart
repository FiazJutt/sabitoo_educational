import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:sabitoo/Widgets/my_fields.dart';

class PaymentDetailsDialog extends StatelessWidget {
  final String brandTitle; // e.g., Orange Money Details / MTN Money Details
  final String itemTitle;  // e.g., Blue Badge
  final String priceLabel; // e.g., $9.99
  final String helperText; // e.g., Enter your Orange Money details...
  final Color brandColor;
  final VoidCallback? onComplete; // notify method dialog to show processing

  PaymentDetailsDialog({
    super.key,
    required this.brandTitle,
    required this.itemTitle,
    required this.priceLabel,
    required this.helperText,
    required this.brandColor,
    this.onComplete,
  }) : _phoneController = TextEditingController(),
       _pwdController = TextEditingController(),
       _pwdObscure = ValueNotifier<bool>(true),
       _formKey = GlobalKey<FormState>();

  final TextEditingController _phoneController;
  final TextEditingController _pwdController;
  final ValueNotifier<bool> _pwdObscure;
  final GlobalKey<FormState> _formKey;

  @override
  Widget build(BuildContext context) {
    final isOrange = brandTitle.toLowerCase().contains('orange');
    final brandName = isOrange ? 'Orange Money' : 'MTN Money';
    final numberLabel = 'payment_enter_number'.tr(namedArgs: {'brand': brandName});
    final pinLabel = 'payment_enter_pin'.tr();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                color: brandColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          brandTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$itemTitle - $priceLabel',
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          helperText,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white),
                  )
                ],
              ),
            ),

            Container(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _RequiredLabel(text: numberLabel),
                    const SizedBox(height: 6),
                    MyFields.textField(
                      controller: _phoneController,
                      hintText: numberLabel,
                      keyboardType: TextInputType.phone,
                      borderColor: const Color(0xFFD1D5DB),
                      fillColor: Colors.white,
                      borderRadius: 10,
                      validator: (v) {
                        final value = (v ?? '').trim();
                        if (value.isEmpty) return 'Required';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    _RequiredLabel(text: pinLabel),
                    const SizedBox(height: 6),
                    MyFields.textField(
                      controller: _pwdController,
                      hintText: pinLabel,
                      keyboardType: TextInputType.number,
                      borderColor: const Color(0xFFD1D5DB),
                      fillColor: Colors.white,
                      borderRadius: 10,
                      obscureText: true,
                      validator: (v) {
                        final value = (v ?? '').trim();
                        if (value.isEmpty) return 'Required';
                        if (!RegExp(r'^\d+ ?$').hasMatch(value)) return 'PIN must be numeric';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: brandColor, width: 1.5),
                              foregroundColor: brandColor,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text('btn_cancel'.tr()),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: brandColor,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              elevation: 6,
                              shadowColor: Colors.black.withOpacity(0.25),
                            ),
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                Navigator.of(context).pop();
                                if (onComplete != null) onComplete!();
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Please fill all required fields')),
                                );
                              }
                            },
                            child: Text('btn_complete_payment'.tr(), style: const TextStyle(color: Colors.white)),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequiredLabel extends StatelessWidget {
  final String text;
  const _RequiredLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        text: text,
        style: const TextStyle(color: Colors.black, fontSize: 14, fontWeight: FontWeight.w600),
        children: const [
          TextSpan(text: ' *', style: TextStyle(color: Colors.red)),
        ],
      ),
    );
  }
}
