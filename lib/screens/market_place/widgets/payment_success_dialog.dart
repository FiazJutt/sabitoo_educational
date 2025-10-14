import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:sabitoo/core/constants/app_images.dart';

class PaymentSuccessDialog extends StatelessWidget {
  final String badgeTitle;
  final String amount;
  final String methodName;

  const PaymentSuccessDialog({
    super.key,
    required this.badgeTitle,
    required this.amount,
    required this.methodName,
  });

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF0A8D34);
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: const BoxDecoration(
                  // color: Color(0xFFDFFAE7),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Image.asset(AppImages.icsuccess),
                // child: const Icon(Icons.check, size: 46, color: accent),
              ),
              const SizedBox(height: 16),
              Text(
                'pay_success_title'.tr(),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'pay_success_summary'.tr(namedArgs: {'badge': badgeTitle}),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE9F3EA),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: accent),
                ),
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    _kv('pay_label_badge'.tr(), badgeTitle),
                    const SizedBox(height: 8),
                    _kv('pay_label_amount'.tr(), amount),
                    const SizedBox(height: 8),
                    _kv('pay_label_method'.tr(), methodName),
                    const SizedBox(height: 8),
                    _kv('pay_label_status'.tr(), 'pay_status_completed'.tr(), valueColor: accent),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'pay_success_summary'.tr(namedArgs: {'badge': badgeTitle}),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('pay_success_continue'.tr()),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _kv(String k, String v, {Color? valueColor}) {
    return Row(
      children: [
        Expanded(
          child: Text(k, style: const TextStyle(color: Colors.black54)),
        ),
        Text(v, style: TextStyle(color: valueColor ?? Colors.black87, fontWeight: FontWeight.w700)),
      ],
    );
  }
}
