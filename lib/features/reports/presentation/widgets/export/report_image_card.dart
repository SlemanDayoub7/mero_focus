import 'package:flutter/material.dart';

import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../data/export/export_data.dart';
import '../../formatting/date_labels.dart';
import '../../formatting/report_locale.dart';
import '../../formatting/report_texts.dart';
import '../../theme/report_palette.dart';
import '../achievements/hours_badge.dart';
import 'share_pill.dart';
import 'share_stat.dart';
import 'share_task_bar.dart';
import 'share_week_bars.dart';

/// The shareable image. What it shows depends on what the user selected: the
/// hero number, a mini chart of the last 7 days, the goal ring, the streak and
/// the top tasks. It scales its content down if a lot is selected.
class ReportImageCard extends StatelessWidget {
  const ReportImageCard({super.key, required this.data, required this.options});

  final ExportData data;
  final ExportOptions options;

  static const double width = 360;

  static double heightFor(ExportImageSize size) =>
      size == ExportImageSize.story ? 640 : 450;

  @override
  Widget build(BuildContext context) {
    final c = context.rc;
    final l10n = context.l10n;
    final items = options.items;
    final summary = data.summary;
    final muted = AppTypography.caption.copyWith(
      color: c.textMuted,
      decoration: TextDecoration.none,
    );

    final goalPercent = (data.goalDays * 100 / data.rangeDays).round();

    // Hero: the first selected item in this priority order.
    final hero = items.contains(ExportItem.achievements)
        ? ExportItem.achievements
        : items.contains(ExportItem.summary)
        ? ExportItem.summary
        : items.contains(ExportItem.goal)
        ? ExportItem.goal
        : items.contains(ExportItem.streak)
        ? ExportItem.streak
        : null;
    final heroValue = switch (hero) {
      ExportItem.achievements => data.hours.toStringAsFixed(
        data.hours < 100 ? 1 : 0,
      ),
      ExportItem.summary => ReportTexts.duration(context, summary.totalMinutes),
      ExportItem.goal => '$goalPercent%',
      ExportItem.streak => '${data.streak.current}',
      _ => null,
    };
    final heroLabel = switch (hero) {
      ExportItem.achievements => l10n.reportsStoryHoursLabel,
      ExportItem.summary => l10n.reportsFocusTime,
      ExportItem.goal => l10n.reportsGoalDays,
      ExportItem.streak => l10n.reportsCurrentStreak,
      _ => null,
    };
    final heroIsGoal = hero == ExportItem.goal;
    final heroIsStreak = hero == ExportItem.streak;
    final heroIsSummary = hero == ExportItem.summary;

    final showWeek =
        items.contains(ExportItem.achievements) ||
        items.contains(ExportItem.summary);
    final showLabels =
        items.contains(ExportItem.labels) &&
        !options.hideNames &&
        data.topLabels.isNotEmpty;

    final blocks = <Widget>[
      Text(
        l10n.reportsShareTitle,
        style: AppTypography.title.copyWith(
          color: c.textMuted,
          decoration: TextDecoration.none,
        ),
      ),
      const SizedBox(height: 4),
      SharePill(text: ReportTexts.rangeLabel(context, data.range)),
      if (heroValue != null) ...[
        const SizedBox(height: 18),
        Text(
          heroValue,
          maxLines: 1,
          style: TextStyle(
            color: c.accent,
            fontSize: 72,
            fontWeight: FontWeight.w800,
            decoration: TextDecoration.none,
          ),
        ),
        Text(
          heroLabel ?? '',
          style: AppTypography.title.copyWith(
            color: c.text,
            decoration: TextDecoration.none,
          ),
        ),
        if (items.contains(ExportItem.achievements)) ...[
          const SizedBox(height: 8),
          HoursBadge(hours: data.allTimeHours, compact: true),
        ],
      ],
      if (showWeek) ...[
        const SizedBox(height: 20),
        ShareWeekBars(minutes: data.last7Minutes, today: data.today),
      ],
      if (items.contains(ExportItem.summary)) ...[
        const SizedBox(height: 20),
        Row(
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
        ),
      ],
      if (items.contains(ExportItem.goal) && !heroIsGoal) ...[
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 56,
              height: 56,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 56,
                    height: 56,
                    child: CircularProgressIndicator(
                      value: (goalPercent / 100).clamp(0.0, 1.0),
                      strokeWidth: 6,
                      color: c.accent,
                      backgroundColor: c.cardElevated,
                    ),
                  ),
                  Text(
                    '$goalPercent%',
                    style: AppTypography.caption.copyWith(
                      color: c.text,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.reportsGoalDays,
                  style: AppTypography.body.copyWith(
                    color: c.text,
                    decoration: TextDecoration.none,
                  ),
                ),
                Text(
                  l10n.reportsGoalDaysRatio(data.goalDays, data.rangeDays),
                  style: muted,
                ),
              ],
            ),
          ],
        ),
      ],
      if (items.contains(ExportItem.streak) && !heroIsStreak) ...[
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: ShareStat(
                value: '${data.streak.current}',
                label: l10n.reportsCurrentStreak,
                icon: Icons.local_fire_department,
              ),
            ),
            Expanded(
              child: ShareStat(
                value: '${data.streak.longest}',
                label: l10n.reportsLongestStreak,
                icon: Icons.emoji_events_outlined,
              ),
            ),
          ],
        ),
      ],
      if (showLabels) ...[
        const SizedBox(height: 20),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(l10n.reportsImageTopTasks, style: muted),
        ),
        const SizedBox(height: 6),
        for (final entry in data.topLabels)
          ShareTaskBar(
            name: entry.key,
            seconds: entry.value,
            fraction: entry.value / data.topLabels.first.value,
          ),
      ],
      const SizedBox(height: 18),
      Text(
        '${data.today.day} ${monthName(context.reportLocale, data.today.month)} ${data.today.year}',
        style: muted,
      ),
    ];

    return Container(
      width: width,
      height: heightFor(options.imageSize),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.alphaBlend(c.accent.withValues(alpha: 0.22), c.bg),
            c.bg,
          ],
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: width - 48,
          child: Column(mainAxisSize: MainAxisSize.min, children: blocks),
        ),
      ),
    );
  }
}
