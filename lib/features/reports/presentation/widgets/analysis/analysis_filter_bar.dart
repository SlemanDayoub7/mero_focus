import 'package:flutter/material.dart';

import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../theme/report_palette.dart';
import '../common/choice_pills.dart';
import '../common/report_card.dart';

/// Filters shared by the whole Analysis tab: a period and a task (dropdown).
class AnalysisFilterBar extends StatelessWidget {
  const AnalysisFilterBar({
    super.key,
    required this.rangeDays,
    required this.onRangeChanged,
    required this.label,
    required this.labels,
    required this.onLabelChanged,
  });

  /// 0 = all time.
  final int rangeDays;
  final ValueChanged<int> onRangeChanged;

  /// Selected task, null = all tasks.
  final String? label;
  final List<String> labels;
  final ValueChanged<String?> onLabelChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = AppTypography.caption.copyWith(color: context.rc.textMuted);
    return ReportCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.reportsPeriodFilter, style: muted),
          const SizedBox(height: AppSpacing.xs),
          ChoicePills<int>(
            items: [
              (30, l10n.reportsChip30Days),
              (90, l10n.reportsChip90Days),
              (365, l10n.reportsRangeYear),
              (0, l10n.reportsRangeAll),
            ],
            selected: rangeDays,
            onChanged: onRangeChanged,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.reportsTaskFilter, style: muted),
          const SizedBox(height: AppSpacing.xs),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            decoration: BoxDecoration(
              color: context.rc.cardElevated,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: context.rc.border),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String?>(
                isExpanded: true,
                value: labels.contains(label) ? label : null,
                dropdownColor: context.rc.cardElevated,
                iconEnabledColor: context.rc.textMuted,
                style: AppTypography.body.copyWith(
                  color: context.rc.text,
                  fontFamily: AppTypography.familyOf(context),
                ),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(l10n.reportsAllTasks),
                  ),
                  for (final l in labels)
                    DropdownMenuItem<String?>(
                      value: l,
                      child: Text(
                        l,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: onLabelChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
