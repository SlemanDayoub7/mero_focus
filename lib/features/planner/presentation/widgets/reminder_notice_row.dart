import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Permission and failure states use the same quiet shape: what happened, why
/// it matters, and one accessible next step.
class ReminderNoticeRow extends StatelessWidget {
  const ReminderNoticeRow({
    super.key,
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onAction,
    this.errorBody,
    this.busy = false,
  });

  final String title;
  final String body;
  final String? errorBody;
  final String actionLabel;
  final VoidCallback onAction;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final error = errorBody != null;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: error ? colors.errorContainer : colors.primaryContainer,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(
            error ? Icons.error_outline : Icons.notifications_none,
            color: error ? colors.onErrorContainer : colors.onPrimaryContainer,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.bodyStrong.copyWith(
                    color: error
                        ? colors.onErrorContainer
                        : colors.onPrimaryContainer,
                  ),
                ),
                Text(
                  body,
                  style: AppTypography.caption.copyWith(
                    color: error
                        ? colors.onErrorContainer
                        : colors.onPrimaryContainer,
                  ),
                ),
                if (errorBody != null)
                  Text(
                    errorBody!,
                    style: AppTypography.caption.copyWith(
                      color: colors.onErrorContainer,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Semantics(
            button: true,
            label: actionLabel,
            child: OutlinedButton(
              onPressed: busy ? null : onAction,
              child: Text(actionLabel),
            ),
          ),
        ],
      ),
    );
  }
}
