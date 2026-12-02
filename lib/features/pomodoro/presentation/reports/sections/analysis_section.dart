import 'package:flutter/material.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../domain/stats/day_math.dart';
import '../../../domain/stats/focus_analytics.dart';
import '../../../domain/stats/pomodoro_stats.dart';
import '../premium/entitlements.dart';
import '../premium/pro_gate.dart';
import '../widgets/analysis/analysis_filter_bar.dart';
import '../widgets/analysis/analysis_highlights_card.dart';
import '../widgets/analysis/day_parts_card.dart';
import '../widgets/analysis/peak_hours_card.dart';
import '../widgets/analysis/time_distribution_card.dart';
import '../widgets/common/report_async_body.dart';

/// التحليل: فلتر موحّد (الفترة + المهمة) فوق كل البطاقات.
class AnalysisSection extends StatefulWidget {
  const AnalysisSection({super.key});

  @override
  State<AnalysisSection> createState() => _AnalysisSectionState();
}

class _AnalysisSectionState extends State<AnalysisSection> {
  /// 0 = all time.
  int _rangeDays = 90;
  String? _label;

  @override
  Widget build(BuildContext context) {
    return ReportAsyncBody(
      builder: (context, sessions, preferences) {
        final analytics = FocusAnalytics(
          sessions,
          dailyGoalMinutes: preferences.dailyGoalMinutes,
          now: DateTime.now(),
        );
        final today = analytics.today;
        final from = _rangeDays == 0 ? allTimeFrom : addDays(today, -(_rangeDays - 1));
        final to = addDays(today, 1);
        final labels = analytics.labelsByUsage();
        final selected = labels.contains(_label) ? _label : null;
        final labelSet = selected == null ? null : {selected};

        final distribution = analytics.stats.secondsByLabel(from, to).entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        return ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            AnalysisFilterBar(
              rangeDays: _rangeDays,
              onRangeChanged: (v) => setState(() => _rangeDays = v),
              label: selected,
              labels: labels,
              onLabelChanged: (v) => setState(() => _label = v),
            ),
            const SizedBox(height: AppSpacing.md),
            AnalysisHighlightsCard(
              summary: analytics.summary(from, to, labels: labelSet),
            ),
            const SizedBox(height: AppSpacing.md),
            ProGate(
              feature: ProFeature.peakHours,
              child: PeakHoursCard(
                analytics: analytics,
                from: from,
                to: to,
                labels: labelSet,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            DayPartsCard(
              minutes: analytics.dayPartMinutes(from, to, labels: labelSet),
            ),
            const SizedBox(height: AppSpacing.md),
            TimeDistributionCard(
              entries: distribution,
              untitledLabel: context.l10n.reportUntitled,
            ),
          ],
        );
      },
    );
  }
}
