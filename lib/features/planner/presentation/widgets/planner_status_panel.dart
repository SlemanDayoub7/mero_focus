import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_spacing.dart';

/// Labelled loading / error surface. A spinner is never shown on its own, and
/// every failure offers a visible retry.
class PlannerStatusPanel extends StatelessWidget {
  const PlannerStatusPanel({
    super.key,
    this.loading = false,
    this.icon,
    this.iconColor,
    required this.title,
    this.body,
    this.actionLabel,
    this.onAction,
  });

  final bool loading;
  final IconData? icon;
  final Color? iconColor;
  final String title;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (loading)
              Semantics(label: title, child: const CircularProgressIndicator())
            else if (icon != null)
              Icon(icon, size: 40, color: iconColor ?? context.colors.primary),
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              style: context.textStyles.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (body != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                body!,
                style: context.textStyles.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.refresh),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
