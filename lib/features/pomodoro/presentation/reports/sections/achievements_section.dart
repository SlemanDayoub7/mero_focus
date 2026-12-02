import 'package:flutter/material.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../domain/stats/focus_analytics.dart';
import '../pages/session_history_page.dart';
import '../pages/year_review_page.dart';
import '../premium/entitlements.dart';
import '../premium/pro_gate.dart';
import '../theme/report_palette.dart';
import '../widgets/achievements/achievement_tracks_card.dart';
import '../widgets/achievements/hours_badge.dart';
import '../widgets/common/report_async_body.dart';
import '../widgets/common/report_card.dart';
import '../widgets/common/report_link_tile.dart';

/// الإنجازات: ميدالية الساعات، المستويات، وصفحات إضافية.
class AchievementsSection extends StatelessWidget {
  const AchievementsSection({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return ReportAsyncBody(
      builder: (context, sessions, preferences) {
        final analytics = FocusAnalytics(
          sessions,
          dailyGoalMinutes: preferences.dailyGoalMinutes,
          now: DateTime.now(),
        );

        return ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            ProGate(
              feature: ProFeature.achievements,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HoursBadge(hours: analytics.totalHours()),
                  const SizedBox(height: AppSpacing.md),
                  AchievementTracksCard(tracks: analytics.achievementTracks()),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ReportCard(
              child: Column(
                children: [
                  ProGate(
                    feature: ProFeature.sessionHistory,
                    child: ReportLinkTile(
                      icon: Icons.history,
                      title: context.l10n.reportsSessionHistory,
                      subtitle: context.l10n.reportsSessionHistorySub,
                      onTap: () => _open(context, const SessionHistoryPage()),
                    ),
                  ),
                  Divider(height: 1, color: context.rc.border),
                  ProGate(
                    feature: ProFeature.yearReview,
                    child: ReportLinkTile(
                      icon: Icons.auto_awesome_outlined,
                      title: context.l10n.reportsYearReview,
                      subtitle: context.l10n.reportsYearReviewSub,
                      onTap: () => _open(context, const YearReviewPage()),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
