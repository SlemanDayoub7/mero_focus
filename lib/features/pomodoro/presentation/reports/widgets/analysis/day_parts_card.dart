import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/l10n/l10n_context.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../domain/stats/focus_models.dart';
import '../../formatting/report_texts.dart';
import '../../theme/report_palette.dart';
import '../../widgets/common/empty_data_box.dart';
import '../../widgets/common/report_card.dart';

/// How focus time splits across night, morning, afternoon and evening.
class DayPartsCard extends StatelessWidget {
  const DayPartsCard({super.key, required this.minutes});

  /// Minutes per [DayPart], in [DayPart] order.
  final List<double> minutes;

  String _name(BuildContext context, DayPart part) {
    final l10n = context.l10n;
    return switch (part) {
      DayPart.night => l10n.reportsPartNight,
      DayPart.morning => l10n.reportsPartMorning,
      DayPart.afternoon => l10n.reportsPartAfternoon,
      DayPart.evening => l10n.reportsPartEvening,
    };
  }

  @override
  Widget build(BuildContext context) {
    final total = minutes.fold<double>(0, (a, b) => a + b);
    final colors = context.rc.chart;

    return ReportCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.reportsDayParts,
            style: AppTypography.title.copyWith(color: context.rc.text),
          ),
          const SizedBox(height: AppSpacing.md),
          if (total <= 0)
            EmptyDataBox(label: context.l10n.reportsNotEnoughData)
          else ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 14,
                child: Row(
                  children: [
                    for (var i = 0; i < minutes.length; i++)
                      if (minutes[i] > 0)
                        Expanded(
                          flex: math.max(1, (minutes[i] * 1000).round()),
                          child: Container(color: colors[i]),
                        ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            for (var i = 0; i < DayPart.values.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: colors[i],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        _name(context, DayPart.values[i]),
                        style: AppTypography.body.copyWith(
                          color: context.rc.text,
                        ),
                      ),
                    ),
                    Text(
                      '${(minutes[i] * 100 / total).round()}%',
                      style: AppTypography.caption.copyWith(
                        color: colors[i],
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      ReportTexts.duration(context, minutes[i].round()),
                      style: AppTypography.caption.copyWith(
                        color: context.rc.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
