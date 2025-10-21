import 'package:flutter/material.dart';
import 'package:sabitoo/core/constants/app_colors.dart';

/// A reusable card widget with a top blue border, consistent with the PostCard design.
/// This widget can be used throughout the app for a consistent UI experience.
class StyledCard extends StatelessWidget {
  final Widget? child;
  final List<Widget>? children;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;

  const StyledCard({
    super.key,
    this.child,
    this.children,
    this.margin,
    this.padding,
  }) : assert(
         child == null || children == null,
         'Cannot provide both child and children. Use either child for single widget or children for multiple widgets.',
       );

  @override
  Widget build(BuildContext context) {
    return Container(
      // margin: margin ?? const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderGray, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top blue bar (11px) - consistent with PostCard
          Container(
            height: 11,
            decoration: const BoxDecoration(
              color: AppColors.primaryBlue,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
          ),

          // Content area with padding
          Padding(
            padding: padding ?? const EdgeInsets.all(12.0),
            child:
                child ??
                (children != null
                    ? Column(children: children!)
                    : const SizedBox()),
          ),
        ],
      ),
    );
  }
}
