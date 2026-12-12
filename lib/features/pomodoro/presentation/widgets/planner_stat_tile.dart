import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../../core/widgets/collage/paper_number.dart';

/// A compact label/value card used by the planner summaries and reports.
///
/// The value is printed as a paper cut-out: warm ink with a hard under-print
/// and the almost-square corner of a trimmed sheet. The label is ordinary copy
/// and keeps the accessible `onSurfaceVariant` ink.
class PlannerStatTile extends StatelessWidget {
  const PlannerStatTile({
    super.key,
    required this.label,
    required this.value,
    this.icon,
  });

  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '$label: $value',
      child: ExcludeSemantics(
        child: Card(
          elevation: 0,
          margin: const EdgeInsets.all(AppSpacing.xs),
          color: context.colors.surfaceContainerHigh,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusPaper),
            side: const BorderSide(color: AppColors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.md,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 24, color: context.colors.primary),
                  const SizedBox(height: AppSpacing.sm),
                ],
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: PaperText(
                    value,
                    maxLines: 1,
                    softWrap: false,
                    textAlign: TextAlign.center,
                    style: AppTypography.heading.copyWith(
                      color: context.colors.onSurface,
                    ),
                    shade: AppColors.underPrint(context.colors.primary, 0.4),
                    shadowOffset: const Offset(0, 2),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                AppText(
                  label,
                  variant: AppTextVariant.caption,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
