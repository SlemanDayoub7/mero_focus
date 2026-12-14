import 'package:flutter/material.dart';

import '../../../../core/formatting/duration_labels.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../controllers/focus_totals.dart';

/// All-time total of a fixed task: focus time on the left, completed sessions
/// on the right.
class SubtaskTotalCard extends StatelessWidget {
  const SubtaskTotalCard({super.key, required this.total});

  final FocusTotal total;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.subtaskTotalAllTime,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    total.time.label(l10n),
                    style: theme.textTheme.headlineSmall,
                  ),
                ],
              ),
            ),
            Text(
              l10n.subjectSessionsDone(total.sessions),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
