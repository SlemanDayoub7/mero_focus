import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/widgets/collage/collage_marks.dart';
import '../../../focus/domain/analytics/focus_analytics.dart';
import '../../../focus/domain/analytics/pomodoro_stats.dart';
import '../../../focus/domain/entities/focus_session.dart';
import '../../../focus/domain/entities/planner_preferences.dart';
import '../../../focus/presentation/providers/focus_providers.dart';
import '../../domain/models/report_period.dart';
import '../providers/report_providers.dart';
import '../sections/achievements_section.dart';
import '../sections/activity_section.dart';
import '../sections/analysis_section.dart';
import '../sections/overview_section.dart';
import '../theme/report_palette.dart';
import '../widgets/common/keep_alive_tab.dart';
import '../widgets/export/export_sheet.dart';

/// Reports screen: four sections behind a top TabBar (the screen is already
/// opened from the app's bottom navigation). The selected period is kept here
/// so it survives switching tabs.
class ReportsPage extends ConsumerStatefulWidget {
  const ReportsPage({super.key});

  @override
  ConsumerState<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends ConsumerState<ReportsPage> {
  ReportPeriod _period = ReportPeriod.month;
  late DateTime _cursor;

  @override
  void initState() {
    super.initState();
    // Was hard-coded to 27 Nov 2026, which froze the report on that day.
    _cursor = startOfDay(DateTime.now());
  }

  void _openShare() {
    final sessions = ref.read(reportSessionsProvider);
    final preferences = ref.read(plannerPreferencesProvider);
    if (sessions is! AsyncData<List<FocusSession>> ||
        preferences is! AsyncData<PlannerPreferences>) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.errorLoadFailed)));
      return;
    }
    final analytics = FocusAnalytics(
      sessions.value,
      dailyGoalMinutes: preferences.value.dailyGoalMinutes,
      now: DateTime.now(),
    );
    unawaited(showReportExportSheet(context, analytics: analytics));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final demoOn = ref.watch(demoDataProvider);
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: context.rc.bg,
        appBar: AppBar(
          backgroundColor: context.rc.bg,
          foregroundColor: context.rc.text,
          elevation: 0,
          // Same signature as every other screen: the title is printed on the
          // canvas with the hand-drawn underline stretched to its own width.
          title: IntrinsicWidth(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.reports,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(color: context.rc.text),
                ),
                const SizedBox(height: 1),
                const SquiggleUnderline(height: 4, seed: 4),
              ],
            ),
          ),
          actions: [
            IconButton(
              tooltip: context.l10n.reportsShareTooltip,
              onPressed: _openShare,
              icon: const Icon(Icons.ios_share),
            ),
            if (kDebugMode)
              PopupMenuButton<String>(
                tooltip: l10n.actionMore,
                icon: const Icon(Icons.more_vert),
                onSelected: (_) => ref.read(demoDataProvider.notifier).toggle(),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'demo',
                    child: Text(
                      demoOn ? 'Demo data: turn off' : 'Demo data: turn on',
                    ),
                  ),
                ],
              ),
          ],
          bottom: TabBar(
            indicatorColor: context.rc.accent,
            indicatorWeight: 3,
            labelColor: context.rc.text,
            unselectedLabelColor: context.rc.textMuted,
            labelPadding: const EdgeInsets.symmetric(horizontal: 4),
            labelStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            tabs: [
              Tab(text: context.l10n.reportsTabOverview),
              Tab(text: context.l10n.reportsTabActivity),
              Tab(text: context.l10n.reportsTabAnalysis),
              Tab(text: context.l10n.reportsTabAchievements),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            KeepAliveTab(
              child: OverviewSection(
                period: _period,
                cursor: _cursor,
                onPeriodChanged: (p) => setState(() => _period = p),
                onCursorChanged: (d) => setState(() => _cursor = d),
              ),
            ),
            const KeepAliveTab(child: ActivitySection()),
            const KeepAliveTab(child: AnalysisSection()),
            const KeepAliveTab(child: AchievementsSection()),
          ],
        ),
      ),
    );
  }
}
