import 'package:flutter/material.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/l10n/l10n_context.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../domain/stats/focus_models.dart';
import '../../formatting/report_texts.dart';
import '../../theme/report_palette.dart';
import '../../widgets/common/report_card.dart';
import '../../widgets/common/sub_stat_box.dart';

/// Key numbers for the selected period and task.
class AnalysisHighlightsCard extends StatelessWidget {
  const AnalysisHighlightsCard({super.key, required this.summary});

  final AnalysisSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tiles = <(String, String)>[
      (l10n.reportsFocusTime, ReportTexts.duration(context, summary.totalMinutes)),
      (l10n.reportsHlSessions, '${summary.sessions}'),
      (
        l10n.reportsHlAvgSession,
        ReportTexts.duration(context, summary.avgSessionMinutes.round()),
      ),
      (
        l10n.reportsTrackDeep,
        ReportTexts.duration(context, summary.longestSessionMinutes),
      ),
      (l10n.reportsFocusDays, '${summary.activeDays}'),
      (
        l10n.reportsHlAvgActiveDay,
        ReportTexts.duration(context, summary.avgActiveDayMinutes.round()),
      ),
      (l10n.reportsHlCompletion, '${(summary.completionRate * 100).round()}%'),
    ];

    return ReportCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.reportsAnalysisHighlights,
            style: AppTypography.title.copyWith(color: context.rc.text),
          ),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = AppSpacing.sm;
              final width = (constraints.maxWidth - gap) / 2;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final (label, value) in tiles)
                    SizedBox(
                      width: width,
                      child: SubStatBox(title: label, value: value),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
