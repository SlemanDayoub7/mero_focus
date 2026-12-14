import 'package:flutter/material.dart';

import '../../../../../core/formatting/duration_labels.dart';
import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../focus/domain/entities/focus_session.dart';
import '../../../../focus/domain/entities/session_type.dart';
import '../../formatting/date_labels.dart';
import '../../formatting/phase_label.dart';
import '../../theme/report_palette.dart';

/// One session row in the day details sheet: type dot, label, start time and
/// the time actually spent.
class DaySessionTile extends StatelessWidget {
  const DaySessionTile({super.key, required this.session});

  final FocusSession session;

  @override
  Widget build(BuildContext context) {
    final typeColor = switch (session.sessionType) {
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
        decoration: BoxDecoration(color: typeColor, shape: BoxShape.circle),
      ),
      title: Text(
        session.label.isEmpty
            ? phaseLabel(session.sessionType, context.l10n)
            : session.label,
        style: AppTypography.body.copyWith(color: context.rc.text),
      ),
      subtitle: Text(
        timeOfDayLabel(context.l10n, session.startTime),
        style: AppTypography.caption.copyWith(color: context.rc.textMuted),
      ),
      trailing: Text(
        session.actualDuration.labelOf(context),
        style: AppTypography.caption.copyWith(color: context.rc.textMuted),
      ),
    );
  }
}
