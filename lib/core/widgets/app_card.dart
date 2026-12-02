import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// The single card shape of the app.
///
/// A solid surface, a 1 px border and a [AppSpacing.radiusCard] radius, with no
/// shadow. Passing [onTap] adds an ink response while keeping the same shape;
/// the splash is clipped to the rounded corners.
///
/// Cards sit directly on the canvas; controls inside them should use
/// [AppColors.elevated] instead of nesting another card.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.color = AppColors.card,
    this.borderColor = AppColors.border,
    this.radius = AppSpacing.radiusCard,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);
    final decoration = BoxDecoration(
      color: color,
      borderRadius: borderRadius,
      border: Border.all(color: borderColor),
    );
    final content = Padding(padding: padding, child: child);

    if (onTap == null) {
      return Container(decoration: decoration, child: content);
    }

    return Material(
      type: MaterialType.transparency,
      child: Ink(
        decoration: decoration,
        child: InkWell(
          borderRadius: borderRadius,
          onTap: onTap,
          child: content,
        ),
      ),
    );
  }
}
