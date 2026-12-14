import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../theme/report_palette.dart';

/// Slider dialog for the weekly goal (whole hours). Returns minutes or null.
Future<int?> showWeeklyGoalDialog(BuildContext context, int initialMinutes) {
  var hours = math.max(1, math.min(70, (initialMinutes / 60).round()));
  return showDialog<int>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        backgroundColor: context.rc.card,
        title: Text(
          context.l10n.reportsWeeklyGoalDialogTitle,
          style: TextStyle(color: context.rc.text),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.l10n.reportsHoursPerWeek(hours),
              style: AppTypography.title.copyWith(color: context.rc.accent),
            ),
            Slider(
              value: hours.toDouble(),
              min: 1,
              max: 70,
              divisions: 69,
              onChanged: (v) => setState(() => hours = v.round()),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(context.l10n.reportsCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(hours * 60),
            child: Text(context.l10n.reportsSave),
          ),
        ],
      ),
    ),
  );
}
