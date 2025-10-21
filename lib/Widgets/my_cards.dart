import 'package:flutter/material.dart';
import 'styled_card.dart';

/// Centralized card widgets: exposes `StyledCard` for consistent UI components.
class MyCards {
  const MyCards._();

  /// Re-export helper for styled card to keep a consistent import point.
  static Widget styledCard({
    Key? key,
    Widget? child,
    List<Widget>? children,
    EdgeInsetsGeometry? margin,
    EdgeInsetsGeometry? padding,
  }) {
    return StyledCard(
      key: key,
      child: child,
      children: children,
      margin: margin,
      padding: padding,
    );
  }
}
