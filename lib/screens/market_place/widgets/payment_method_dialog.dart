import 'package:flutter/material.dart';
import 'package:sabitoo/core/constants/app_images.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:sabitoo/screens/market_place/widgets/payment_details_dialog.dart';
import 'package:sabitoo/screens/market_place/widgets/payment_success_dialog.dart';
import 'package:sabitoo/screens/market_place/widgets/payment_failed_dialog.dart';
import 'package:provider/provider.dart';
import 'package:sabitoo/providers/payment_provider.dart';

class PaymentMethodDialog extends StatefulWidget {
  final String itemTitle;
  final String priceLabel;
  final VoidCallback onOrangeMoney;
  final VoidCallback onMtnMoney;

  const PaymentMethodDialog({
    super.key,
    required this.itemTitle,
    required this.priceLabel,
    required this.onOrangeMoney,
    required this.onMtnMoney,
  });
  ///void _openDetails(BuildContext context, {required String brand, required Color color}) {
    // final helper = brand.toLowerCase().contains('orange')
    //     ? 'payment_details_helper_orange'.tr()
    //     : 'payment_details_helper_mtn'.tr();
    // showDialog(
  @override
  State<PaymentMethodDialog> createState() => _PaymentMethodDialogState();
}

class _PaymentMethodDialogState extends State<PaymentMethodDialog> {
  String? _processing; // 'orange' | 'mtn'

  Future<void> _showResult({required bool success, required String method}) async {
    // Show success/failure dialog
    if (success) {
      await showDialog(
        context: context,
        builder: (_) => PaymentSuccessDialog(
          badgeTitle: widget.itemTitle,
          amount: widget.priceLabel,
          methodName: method,
        ),
      );
    } else {
      await showDialog(
        context: context,
        builder: (_) => PaymentFailedDialog(
          badgeTitle: widget.itemTitle,
          amount: widget.priceLabel,
          methodName: method,
        ),
      );
    }
  }

  void _startFlow({required String key, required String brand, required Color color}) async {
    final paymentProvider = context.read<PaymentProvider>();
    final amountCents = _parseAmount(widget.priceLabel);
    String? paymentId;

    await showDialog(
      context: context,
      builder: (_) => PaymentDetailsDialog(
        brandTitle: '$brand Details',
        itemTitle: widget.itemTitle,
        priceLabel: widget.priceLabel,
        helperText: brand.toLowerCase().contains('orange')
            ? 'payment_details_helper_orange'.tr()
            : 'payment_details_helper_mtn'.tr(),
        brandColor: color,
        onComplete: () async {
          paymentId = await paymentProvider.createPendingPayment(
            badgeTitle: widget.itemTitle,
            amountCents: amountCents,
            currency: 'USD',
            method: brand,
          );
          setState(() { _processing = key; });
          // Simulate processing; replace with real backend/webhook
          await Future.delayed(const Duration(seconds: 2));
          final success = true; // mock
          setState(() { _processing = null; });
          if (success) {
            await paymentProvider.markSuccess(paymentId: paymentId!, badgeKey: widget.itemTitle);
          } else {
            await paymentProvider.markFailed(paymentId: paymentId!);
          }
          await _showResult(success: success, method: brand);
        },
      ),
    );
  }

  int _parseAmount(String priceLabel) {
    // expects like $9.99 → 999
    final cleaned = priceLabel.replaceAll(RegExp(r'[^0-9.]'), '');
    final value = double.tryParse(cleaned) ?? 0.0;
    return (value * 100).round();
  }

  @override
  Widget build(BuildContext context) {
    const headerColor = Color(0xFF4D63F5);
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              decoration: const BoxDecoration(
                color: headerColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 2),
                        Text(
                          'dialog_payment_title'.tr(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${widget.itemTitle} - ${widget.priceLabel}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _PaymentOptionTile(
                    borderColor: const Color(0xFFFF7800),
                    fillColor: const Color(0x1AFF7800),
                    logo: const CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.white,
                      backgroundImage: AssetImage(AppImages.orangeMoneyLogo),
                    ),
                    title: 'payment_orange_money'.tr(),
                    subtitle: _processing == 'orange' ? 'payment_processing'.tr() : 'payment_mobile'.tr(),
                    processing: _processing == 'orange',
                    onTap: () {
                      widget.onOrangeMoney();
                      _startFlow(key: 'orange', brand: 'Orange Money', color: const Color(0xFFFF7800));
                    },
                  ),
                  const SizedBox(height: 12),
                  _PaymentOptionTile(
                    borderColor: const Color(0xFF0D9488),
                    fillColor: const Color(0x1A0D9488),
                    logo: const CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.white,
                      backgroundImage: AssetImage(AppImages.mtnMoneyLogo),
                    ),
                    title: 'payment_mtn_money'.tr(),
                    subtitle: _processing == 'mtn' ? 'payment_processing'.tr() : 'payment_mobile'.tr(),
                    processing: _processing == 'mtn',
                    onTap: () {
                      widget.onMtnMoney();
                      _startFlow(key: 'mtn', brand: 'MTN Money', color: const Color(0xFF0D9488));
                    },
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: headerColor,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 6,
                        shadowColor: Colors.black.withOpacity(0.25),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text('btn_cancel'.tr(), style: const TextStyle(color: Colors.white)),
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class _PaymentOptionTile extends StatelessWidget {
  final Color borderColor;
  final Color fillColor;
  final Widget logo;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool processing;

  const _PaymentOptionTile({
    required this.borderColor,
    required this.fillColor,
    required this.logo,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.processing = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Row(
          children: [
            logo,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (processing) const SizedBox(width: 8),
                      if (processing) const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(color: processing ? borderColor : Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
