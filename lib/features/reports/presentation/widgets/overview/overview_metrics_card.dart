import 'package:flutter/material.dart';

import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../domain/logic/overview_data.dart';
import '../../theme/report_palette.dart';
import '../common/metric_tile.dart';
import '../common/report_card.dart';

/// Six-figure summary: focus hours and completed sessions for all time, this
/// week and today.
class OverviewMetricsCard extends StatelessWidget {
  const OverviewMetricsCard({super.key, required this.data});

  final OverviewData data;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = context.rc.accent;

    return ReportCard(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  value: (data.allTime.inMinutes / 60).toStringAsFixed(1),
                  label: l10n.reportsTotalFocusHours,
                  accentColor: accent,
                ),
              ),
              Expanded(
                child: MetricTile(
                  value: (data.weekTotal.inMinutes / 60).toStringAsFixed(1),
                  label: l10n.reportsWeekFocusHours,
                  accentColor: accent,
                ),
              ),
              Expanded(
                child: MetricTile(
                  value: (data.todayTotal.inMinutes / 60).toStringAsFixed(1),
                  label: l10n.reportsTodayFocusHours,
                  accentColor: accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  value: '${data.totalCompleted}',
                  label: l10n.reportsTotalCompleted,
                  accentColor: accent,
                ),
              ),
              Expanded(
                child: MetricTile(
                  value: '${data.weekCompleted}',
                  label: l10n.reportsWeekCompleted,
                  accentColor: accent,
                ),
              ),
              Expanded(
                child: MetricTile(
                  value: '${data.todayCompleted}',
                  label: l10n.reportsTodayCompleted,
                  accentColor: accent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
