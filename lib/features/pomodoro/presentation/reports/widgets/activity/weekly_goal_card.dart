import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../core/l10n/l10n_context.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../domain/stats/day_math.dart';
import '../../formatting/report_texts.dart';
import '../../notifications/weekly_report_scheduler.dart';
import '../../settings/report_settings.dart';
import '../../theme/report_palette.dart';
import '../../widgets/common/report_card.dart';

/// This week's progress toward a weekly goal, with the goal editor and (when
/// a [WeeklyReportScheduler] is provided) the weekly reminder switch.
class WeeklyGoalCard extends ConsumerWidget {
  const WeeklyGoalCard({
    super.key,
    required this.weekSeconds,
    required this.dailyGoalMinutes,
    required this.now,
  });

  final int weekSeconds;
  final int dailyGoalMinutes;
  final DateTime now;

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    int currentMinutes,
  ) async {
    final suggestion = currentMinutes > 0
        ? currentMinutes
        : dailyGoalMinutes * 5;
    final minutes = await showWeeklyGoalDialog(context, suggestion);
    if (minutes == null) return;
    await ref.read(reportSettingsProvider.notifier).setWeeklyGoal(minutes);
  }

  Future<void> _toggleReminder(
    BuildContext context,
    WidgetRef ref,
    bool on,
  ) async {
    // Read everything that needs `context` before the first await.
    final l10n = context.l10n;
    final scheduler = ref.read(weeklyReportSchedulerProvider);
    final notifier = ref.read(reportSettingsProvider.notifier);
    if (scheduler != null) {
      if (on) {
        await scheduler.schedule(
          title: l10n.reportsWeeklyNotifTitle,
          body: l10n.reportsWeeklyNotifBody,
        );
      } else {
        await scheduler.cancel();
      }
    }
    await notifier.setWeeklyReportEnabled(on);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings =
        ref.watch(reportSettingsProvider).value ?? const ReportSettings();
    final goalMinutes = settings.weeklyGoalMinutes;
    final hasScheduler = ref.watch(weeklyReportSchedulerProvider) != null;

    if (goalMinutes <= 0) {
      return ReportCard(
        child: Row(
          children: [
            Icon(Icons.event_available_outlined, color: context.rc.accent),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                l10n.reportsSetWeeklyGoalCta,
                style: AppTypography.body.copyWith(color: context.rc.text),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            FilledButton(
              onPressed: () => unawaited(_edit(context, ref, 0)),
              child: Text(l10n.reportsSetGoalButton),
            ),
          ],
        ),
      );
    }

    final goalSeconds = goalMinutes * 60;
    final progress = math.min(1.0, weekSeconds / goalSeconds);
    final done = weekSeconds >= goalSeconds;
    // Saturday = 1 ... Friday = 7.
    final elapsedDays = weekdayIndex(now) + 1;
    final daysLeft = 7 - elapsedDays;
    // On track = at least the share of the week that has fully passed.
    final onTrack = progress >= (elapsedDays - 1) / 7;
    final color = done
        ? context.rc.success
        : onTrack
        ? context.rc.accent
        : context.rc.warning;
    final status = done
        ? l10n.reportsWeeklyDone
        : onTrack
        ? l10n.reportsWeeklyOnTrack
        : l10n.reportsWeeklyBehind;

    return ReportCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.reportsWeeklyGoalTitle,
                  style: AppTypography.title.copyWith(color: context.rc.text),
                ),
              ),
              TextButton(
                onPressed: () => unawaited(_edit(context, ref, goalMinutes)),
                child: Text(l10n.reportsEditGoal),
              ),
            ],
          ),
          Text(
            l10n.reportsGoalProgress(
              ReportTexts.duration(context, weekSeconds ~/ 60),
              ReportTexts.duration(context, goalMinutes),
            ),
            style: AppTypography.body.copyWith(color: context.rc.text),
          ),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              color: color,
              backgroundColor: context.rc.cardElevated,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            done ? status : '$status • ${l10n.reportsWeeklyDaysLeft(daysLeft)}',
            style: AppTypography.caption.copyWith(color: color),
          ),
          if (hasScheduler) ...[
            const SizedBox(height: AppSpacing.xs),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: settings.weeklyReportEnabled,
              onChanged: (on) => unawaited(_toggleReminder(context, ref, on)),
              title: Text(
                l10n.reportsWeeklyReminderToggle,
                style: AppTypography.body.copyWith(color: context.rc.text),
              ),
              subtitle: Text(
                l10n.reportsWeeklyReminderHint,
                style: AppTypography.caption.copyWith(
                  color: context.rc.textMuted,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Slider dialog for the weekly goal (whole hours). Returns minutes or null.
Future<int?> showWeeklyGoalDialog(BuildContext context, int initialMinutes) {
  var hours = math.max(1, math.min(70, (initialMinutes / 60).round()));
  return showDialog<int>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        backgroundColor: context.rc.card,
        title: Text(
          context.l10n.reportsWeeklyGoalDialogTitle,
          style: TextStyle(color: context.rc.text),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.l10n.reportsHoursPerWeek(hours),
              style: AppTypography.title.copyWith(color: context.rc.accent),
            ),
            Slider(
              value: hours.toDouble(),
              min: 1,
              max: 70,
              divisions: 69,
              onChanged: (v) => setState(() => hours = v.round()),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(context.l10n.reportsCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(hours * 60),
            child: Text(context.l10n.reportsSave),
          ),
        ],
      ),
    ),
  );
}
