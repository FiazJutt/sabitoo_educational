import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../core/constants/app_images.dart';

class PaymentFailedDialog extends StatelessWidget {
  final String badgeTitle;
  final String amount;
  final String methodName;

  const PaymentFailedDialog({
    super.key,
    required this.badgeTitle,
    required this.amount,
    required this.methodName,
  });

  @override
  Widget build(BuildContext context) {
    const accent = Colors.red;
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
                  // color: Color(0xFFFFE5E5),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Image.asset(AppImages.icsuccess),
                // child: const Icon(Icons.close, size: 46, color: accent),
              ),
              const SizedBox(height: 16),
              Text(
                'pay_failed_title'.tr(),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'pay_failed_summary'.tr(namedArgs: {'badge': badgeTitle}),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE5E5),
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
                    _kv('pay_label_status'.tr(), 'pay_status_failed'.tr(), valueColor: accent),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'pay_failed_hint'.tr(namedArgs: {'badge': badgeTitle}),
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
                  child: Text('pay_failed_try_again'.tr()),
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
