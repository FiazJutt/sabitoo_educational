import 'package:flutter/material.dart';

class MpBadgeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData leadingIcon;
  final Color borderColor;
  final Color fillTint;
  final Color ctaColor;
  final bool showRibbon;
  final String ribbonText;
  final VoidCallback? onPurchase;

  const MpBadgeCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.leadingIcon,
    required this.borderColor,
    required this.fillTint,
    required this.ctaColor,
    this.showRibbon = false,
    this.ribbonText = 'SPECIAL',
    this.onPurchase,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _BadgeContainer(
          borderColor: borderColor,
          fillTint: fillTint,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _CircleIcon(color: borderColor, icon: leadingIcon),
              const SizedBox(width: 17),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(color: borderColor),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.only(top: showRibbon ? 16 : 0),
                child: _PurchaseButton(color: ctaColor, onTap: onPurchase),
              ),
            ],
          ),
        ),
        if (showRibbon)
          Positioned(
            right: 0,
            top: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: borderColor,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(10),
                  bottomLeft: Radius.circular(10),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.10),
                    blurRadius: 4,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                ribbonText,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _BadgeContainer extends StatelessWidget {
  final Widget child;
  final Color borderColor;
  final Color fillTint;
  const _BadgeContainer({required this.child, required this.borderColor, required this.fillTint});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      constraints: const BoxConstraints(minHeight: 84),
      decoration: BoxDecoration(
        color: fillTint,
        border: Border.all(color: borderColor, width: 2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );
  }
}

class _CircleIcon extends StatelessWidget {
  final Color color;
  final IconData icon;
  const _CircleIcon({required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: color, width: 1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }
}

class _PurchaseButton extends StatelessWidget {
  final Color color;
  final VoidCallback? onTap;
  const _PurchaseButton({required this.color, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ?? () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Purchase tapped')),
        );
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.10),
              blurRadius: 8,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Text(
          'Purchase',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}



















// import 'package:flutter/material.dart';
//
// class MpBadgeCard extends StatelessWidget {
//   final String title;
//   final String subtitle;
//   final IconData leadingIcon;
//   final Color borderColor;
//   final Color fillTint;
//   final Color ctaColor;
//   final bool showRibbon;
//   final String ribbonText;
//   final VoidCallback? onPurchase;
//
//   const MpBadgeCard({
//     super.key,
//     required this.title,
//     required this.subtitle,
//     required this.leadingIcon,
//     required this.borderColor,
//     required this.fillTint,
//     required this.ctaColor,
//     this.showRibbon = false,
//     this.ribbonText = 'SPECIAL',
//     this.onPurchase,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       clipBehavior: Clip.none,
//       children: [
//         _BadgeContainer(
//           borderColor: borderColor,
//           fillTint: fillTint,
//           child: Row(
//             children: [
//               _CircleIcon(color: borderColor, icon: leadingIcon),
//               const SizedBox(width: 17),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Text(
//                       title,
//                       style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                             fontWeight: FontWeight.w700,
//                           ),
//                     ),
//                     const SizedBox(height: 2),
//                     Text(
//                       subtitle,
//                       style: TextStyle(color: borderColor),
//                     ),
//                   ],
//                 ),
//               ),
//               _PurchaseButton(color: ctaColor, onTap: onPurchase),
//             ],
//           ),
//         ),
//         if (showRibbon)
//           Positioned(
//             right: 8,
//             top: -12,
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
//               decoration: BoxDecoration(
//                 color: borderColor,
//                 borderRadius: BorderRadius.circular(10),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.10),
//                     blurRadius: 4,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: Text(
//                 ribbonText,
//                 style: const TextStyle(
//                   color: Colors.white,
//                   fontWeight: FontWeight.w700,
//                 ),
//               ),
//             ),
//           ),
//       ],
//     );
//   }
// }
//
// class _BadgeContainer extends StatelessWidget {
//   final Widget child;
//   final Color borderColor;
//   final Color fillTint;
//   const _BadgeContainer({required this.child, required this.borderColor, required this.fillTint});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.symmetric(vertical: 6),
//       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//       decoration: BoxDecoration(
//         color: fillTint,
//         border: Border.all(color: borderColor, width: 2),
//         borderRadius: BorderRadius.circular(10),
//       ),
//       child: child,
//     );
//   }
// }
//
// class _CircleIcon extends StatelessWidget {
//   final Color color;
//   final IconData icon;
//   const _CircleIcon({required this.color, required this.icon});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: 38,
//       height: 38,
//       decoration: BoxDecoration(
//         color: Colors.white,
//         border: Border.all(color: color, width: 1),
//         shape: BoxShape.circle,
//       ),
//       child: Icon(icon, color: color),
//     );
//   }
// }
//
// class _PurchaseButton extends StatelessWidget {
//   final Color color;
//   final VoidCallback? onTap;
//   const _PurchaseButton({required this.color, this.onTap});
//
//   @override
//   Widget build(BuildContext context) {
//     return InkWell(
//       onTap: onTap ?? () {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Purchase tapped')),
//         );
//       },
//       borderRadius: BorderRadius.circular(10),
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//         decoration: BoxDecoration(
//           color: color,
//           borderRadius: BorderRadius.circular(10),
//         ),
//         child: const Text(
//           'Purchase',
//           style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
//         ),
//       ),
//     );
//   }
// }
