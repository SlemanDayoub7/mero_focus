import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../focus/domain/analytics/focus_analytics.dart';
import '../premium/entitlements.dart';
import '../premium/pro_gate.dart';
import '../widgets/activity/activity_calendar_card.dart';
import '../widgets/common/report_async_body.dart';
import '../widgets/insights/streak_card.dart';
import '../widgets/sheets/day_details_sheet.dart';

/// النشاط: السلسلة + التقويم (شهر/سنة).
class ActivitySection extends StatelessWidget {
  const ActivitySection({super.key});

  @override
  Widget build(BuildContext context) {
    return ReportAsyncBody(
      builder: (context, sessions, preferences) {
        final analytics = FocusAnalytics(
          sessions,
          dailyGoalMinutes: preferences.dailyGoalMinutes,
          now: DateTime.now(),
        );
        final goalSeconds = preferences.dailyGoalMinutes * 60;

        return ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            ProGate(
              feature: ProFeature.streaks,
              child: StreakCard(streaks: analytics.streaks()),
            ),
            const SizedBox(height: AppSpacing.md),
            ActivityCalendarCard(
              analytics: analytics,
              dailyGoalSeconds: goalSeconds,
              onDayTap: (day) =>
                  showDayDetailsSheet(context, day, sessions, goalSeconds),
            ),
          ],
        );
      },
    );
  }
}
