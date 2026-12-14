import 'package:flutter/material.dart';

import '../../../../../core/l10n/l10n_context.dart';
import '../../../../focus/domain/models/analysis_summary.dart';
import '../../formatting/report_texts.dart';
import 'share_stat.dart';

/// Three summary figures for the shareable image: completed sessions, active
/// days and either the average session or the total focus time.
class ShareSummaryRow extends StatelessWidget {
  const ShareSummaryRow({
    super.key,
    required this.summary,
    required this.heroIsSummary,
  });

  final AnalysisSummary summary;
  final bool heroIsSummary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: ShareStat(
            value: '${summary.completed}',
            label: l10n.reportsTrackSessions,
          ),
        ),
        Expanded(
          child: ShareStat(
            value: '${summary.activeDays}',
            label: l10n.reportsFocusDays,
          ),
        ),
        Expanded(
          child: ShareStat(
            value: ReportTexts.duration(
              context,
              heroIsSummary
                  ? summary.avgSessionMinutes.round()
                  : summary.totalMinutes,
            ),
            label: heroIsSummary
                ? l10n.reportsHlAvgSession
                : l10n.reportsFocusTime,
          ),
        ),
      ],
    );
  }
}
