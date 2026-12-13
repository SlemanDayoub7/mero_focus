import 'package:flutter/material.dart';

import '../../../../../core/formatting/duration_labels.dart';
import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../focus/domain/entities/focus_session.dart';
import '../../../../focus/domain/entities/session_type.dart';
import '../../formatting/date_labels.dart';
import '../../formatting/phase_label.dart';
import '../../theme/report_palette.dart';

/// One session in the history list: phase marker, label, start time and the
/// time actually spent.
class SessionHistoryTile extends StatelessWidget {
  const SessionHistoryTile({super.key, required this.session});

  final FocusSession session;

  @override
  Widget build(BuildContext context) {
    final isWork = session.sessionType == SessionType.work;
    final typeColor = switch (session.sessionType) {
      SessionType.work => context.rc.accent,
      SessionType.shortBreak => context.rc.accentAlt,
      SessionType.longBreak => context.rc.success,
    };
    final unfinished = isWork && !session.completed;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      decoration: BoxDecoration(
        color: context.rc.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.rc.border),
      ),
      child: ListTile(
        dense: true,
        leading: Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: typeColor, shape: BoxShape.circle),
        ),
        title: Text(
          session.label.isEmpty
              ? phaseLabel(session.sessionType, context.l10n)
              : session.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.body.copyWith(color: context.rc.text),
        ),
        subtitle: Text(
          unfinished
              ? context.l10n.reportsSessionUnfinished(
                  timeOfDayLabel(context.l10n, session.startTime),
                  session.completionPercentage,
                )
              : timeOfDayLabel(context.l10n, session.startTime),
          style: AppTypography.caption.copyWith(
            color: unfinished ? context.rc.warning : context.rc.textMuted,
          ),
        ),
        trailing: Text(
          session.actualDuration.labelOf(context),
          style: AppTypography.caption.copyWith(color: context.rc.textMuted),
        ),
      ),
    );
  }
}
