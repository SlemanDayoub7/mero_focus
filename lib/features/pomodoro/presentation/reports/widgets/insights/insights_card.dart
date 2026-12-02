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

/// Plain-language takeaways computed from the user's own history.
class InsightsCard extends StatelessWidget {
  const InsightsCard({super.key, required this.insights, this.maxItems = 5});

  final List<FocusInsight> insights;
  final int maxItems;

  @override
  Widget build(BuildContext context) {
    final shown = insights.take(maxItems).toList();
    return ReportCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.reportsInsightsTitle,
            style: AppTypography.title.copyWith(color: context.rc.text),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (shown.isEmpty)
            EmptyDataBox(label: context.l10n.reportsInsightsEmpty)
          else
            for (var i = 0; i < shown.length; i++) ...[
              _InsightRow(insight: shown[i]),
              if (i != shown.length - 1)
                Divider(height: AppSpacing.md, color: context.rc.border),
            ],
        ],
      ),
    );
  }
}

class _InsightRow extends StatelessWidget {
  const _InsightRow({required this.insight});

  final FocusInsight insight;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _style(insight, context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 19, color: color),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              ReportTexts.insight(context, insight),
              style: AppTypography.body.copyWith(color: context.rc.text),
            ),
          ),
        ),
      ],
    );
  }

  static (IconData, Color) _style(FocusInsight insight, BuildContext context) {
    return switch (insight) {
      BestHoursInsight() => (Icons.wb_sunny_outlined, context.rc.warning),
      BestWeekdayInsight() => (
        Icons.calendar_today_outlined,
        context.rc.accentAlt,
      ),
      WeeklyChangeInsight(:final percent) =>
        percent >= 0
            ? (Icons.trending_up, context.rc.success)
            : (Icons.trending_down, context.rc.accent),
      SessionLengthInsight(:final currentMinutes, :final previousMinutes) =>
        currentMinutes >= previousMinutes
            ? (Icons.timer_outlined, context.rc.success)
            : (Icons.timer_outlined, context.rc.warning),
      StreakInsight() => (
        Icons.local_fire_department,
        context.rc.warning,
      ),
      StreakAtRiskInsight() => (
        Icons.local_fire_department,
        context.rc.accent,
      ),
      GoalRateInsight() => (Icons.flag_outlined, context.rc.success),
      LowCompletionInsight() => (
        Icons.info_outline,
        context.rc.warning,
      ),
    };
  }
}
