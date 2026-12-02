import 'package:flutter/material.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/l10n/l10n_context.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../domain/entities/focus_session.dart';
import '../../../../domain/entities/session_type.dart';
import '../../../../domain/stats/day_math.dart';
import '../../../../domain/stats/pomodoro_stats.dart';
import '../../../formatting/duration_labels.dart';
import '../../formatting/date_labels.dart';
import '../../formatting/phase_label.dart';
import '../../formatting/report_locale.dart';
import '../../theme/report_palette.dart';
import '../../widgets/common/empty_data_box.dart';
import '../../widgets/common/metric_tile.dart';

/// Bottom sheet with everything that happened on [day]. Scrolls when the
/// content is taller than the screen; days without sessions show an empty
/// state instead of a progress ring.
void showDayDetailsSheet(
  BuildContext context,
  DateTime day,
  List<FocusSession> sessions,
  int dailyGoalSeconds,
) {
  final dayStart = startOfDay(day);
  final dayEnd = addDays(dayStart, 1);
  final daySessions =
      sessions
          .where(
            (s) =>
                !s.startTime.isBefore(dayStart) && s.startTime.isBefore(dayEnd),
          )
          .toList()
        ..sort((a, b) => a.startTime.compareTo(b.startTime));
  final totalSec = daySessions
      .where((s) => s.sessionType == SessionType.work)
      .fold<int>(0, (sum, s) => sum + s.actualDuration.inSeconds);
  final completedCount = daySessions
      .where((s) => s.sessionType == SessionType.work && s.completed)
      .length;
  final progress = dailyGoalSeconds <= 0
      ? 0.0
      : (totalSec / dailyGoalSeconds).clamp(0.0, 1.0);
  final pct = dailyGoalSeconds <= 0
      ? 0
      : ((totalSec / dailyGoalSeconds) * 100).clamp(0, 999).round();
  final title =
      '${day.day} ${monthName(context.reportLocale, day.month)} ${day.year}';

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.rc.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (sheetContext) => ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(sheetContext).size.height * 0.8,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (daySessions.isNotEmpty) ...[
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
                            // Always a real value: a null value would spin
                            // forever and look like a loading state.
                            value: progress,
                            strokeWidth: 5,
                            color: context.rc.accent,
                            backgroundColor: context.rc.border,
                          ),
                        ),
                        Text(
                          '$pct%',
                          style: AppTypography.caption.copyWith(
                            color: context.rc.text,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                ],
                Expanded(
                  child: Text(
                    title,
                    style: AppTypography.title.copyWith(
                      color: context.rc.text,
                    ),
                  ),
                ),
              ],
            ),
            if (daySessions.isEmpty)
              EmptyDataBox(label: context.l10n.reportsNoDataThisDay)
            else ...[
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: MetricTile(
                      value: Duration(seconds: totalSec).labelOf(context),
                      label: context.l10n.reportsFocusTime,
                      accentColor: context.rc.accent,
                    ),
                  ),
                  Expanded(
                    child: MetricTile(
                      value: '$completedCount',
                      label: context.l10n.reportsCompletedSessions,
                      accentColor: context.rc.accent,
                    ),
                  ),
                  Expanded(
                    child: MetricTile(
                      value: '$pct%',
                      label: context.l10n.reportsGoalAchievement,
                      accentColor: context.rc.text,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: daySessions.length,
                  separatorBuilder: (context, index) =>
                      Divider(height: 1, color: context.rc.border),
                  itemBuilder: (_, idx) {
                    final s = daySessions[idx];
                    final typeColor = switch (s.sessionType) {
                      SessionType.work => context.rc.accent,
                      SessionType.shortBreak => context.rc.accentAlt,
                      SessionType.longBreak => context.rc.success,
                    };
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(top: 6),
                        decoration: BoxDecoration(
                          color: typeColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      title: Text(
                        s.label.isEmpty
                            ? phaseLabel(s.sessionType, context.l10n)
                            : s.label,
                        style: AppTypography.body.copyWith(
                          color: context.rc.text,
                        ),
                      ),
                      subtitle: Text(
                        timeOfDayLabel(context.l10n, s.startTime),
                        style: AppTypography.caption.copyWith(
                          color: context.rc.textMuted,
                        ),
                      ),
                      trailing: Text(
                        s.actualDuration.labelOf(context),
                        style: AppTypography.caption.copyWith(
                          color: context.rc.textMuted,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
