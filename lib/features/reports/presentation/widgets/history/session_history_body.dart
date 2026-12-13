import 'package:flutter/material.dart';

import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../focus/domain/analytics/pomodoro_stats.dart';
import '../../../../focus/domain/entities/focus_session.dart';
import '../../../../focus/domain/entities/session_type.dart';
import '../../theme/report_palette.dart';
import '../common/empty_data_box.dart';
import '../common/report_filter_chip.dart';
import 'session_day_row.dart';
import 'session_history_tile.dart';

enum _TypeFilter { all, focus, breaks }

/// Filter bar and lazy list of the session log. The page owns loading; this
/// widget owns the search, type and label filters.
class SessionHistoryBody extends StatefulWidget {
  const SessionHistoryBody({super.key, required this.sessions});

  final List<FocusSession> sessions;

  @override
  State<SessionHistoryBody> createState() => _SessionHistoryBodyState();
}

class _SessionHistoryBodyState extends State<SessionHistoryBody> {
  final _searchController = TextEditingController();
  String _query = '';
  _TypeFilter _type = _TypeFilter.all;
  bool _onlyUnfinished = false;
  final Set<String> _labels = {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matches(FocusSession s) {
    final isWork = s.sessionType == SessionType.work;
    if (_type == _TypeFilter.focus && !isWork) return false;
    if (_type == _TypeFilter.breaks && isWork) return false;
    if (_onlyUnfinished && (!isWork || s.completed)) return false;
    if (_labels.isNotEmpty && !_labels.contains(s.label)) return false;
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty && !s.label.toLowerCase().contains(q)) return false;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sorted = [...widget.sessions]
      ..sort((a, b) => b.startTime.compareTo(a.startTime));
    final filtered = sorted.where(_matches).toList();

    // Focus time per day, shown in the day headers.
    final workSecondsByDay = <DateTime, int>{};
    for (final s in filtered) {
      if (s.sessionType != SessionType.work) continue;
      final day = startOfDay(s.startTime);
      workSecondsByDay[day] =
          (workSecondsByDay[day] ?? 0) + s.actualDuration.inSeconds;
    }

    // Most-used labels first so the chips stay short.
    final labelSeconds = <String, int>{};
    for (final s in widget.sessions) {
      if (s.sessionType != SessionType.work) continue;
      labelSeconds[s.label] =
          (labelSeconds[s.label] ?? 0) + s.actualDuration.inSeconds;
    }
    final labels = labelSeconds.keys.toList()
      ..sort((a, b) => labelSeconds[b]!.compareTo(labelSeconds[a]!));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.xs,
          ),
          child: TextField(
            controller: _searchController,
            style: TextStyle(color: context.rc.text),
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: context.l10n.reportsSearchHint,
              hintStyle: TextStyle(color: context.rc.textMuted),
              prefixIcon: Icon(Icons.search, color: context.rc.textMuted),
              filled: true,
              fillColor: context.rc.card,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: context.rc.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: context.rc.border),
              ),
            ),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            children: [
              ReportFilterChip(
                label: context.l10n.reportsAll,
                selected: _type == _TypeFilter.all,
                onTap: () => setState(() => _type = _TypeFilter.all),
              ),
              ReportFilterChip(
                label: context.l10n.reportsFilterFocus,
                selected: _type == _TypeFilter.focus,
                onTap: () => setState(() => _type = _TypeFilter.focus),
              ),
              ReportFilterChip(
                label: context.l10n.reportsFilterBreak,
                selected: _type == _TypeFilter.breaks,
                onTap: () => setState(() => _type = _TypeFilter.breaks),
              ),
              ReportFilterChip(
                label: context.l10n.reportsFilterUnfinished,
                selected: _onlyUnfinished,
                onTap: () => setState(() => _onlyUnfinished = !_onlyUnfinished),
              ),
              for (final label in labels.take(12))
                ReportFilterChip(
                  label: label.isEmpty ? l10n.reportUntitled : label,
                  selected: _labels.contains(label),
                  onTap: () => setState(() {
                    if (!_labels.remove(label)) _labels.add(label);
                  }),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              context.l10n.reportsSessionCount(filtered.length),
              style: AppTypography.caption.copyWith(
                color: context.rc.textMuted,
              ),
            ),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: EmptyDataBox(
                    label: context.l10n.reportsNoMatchingSessions,
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final session = filtered[index];
                    final day = startOfDay(session.startTime);
                    final startsDay =
                        index == 0 ||
                        startOfDay(filtered[index - 1].startTime) != day;
                    return Column(
                      children: [
                        if (startsDay)
                          SessionDayRow(
                            day: day,
                            workSeconds: workSecondsByDay[day] ?? 0,
                          ),
                        SessionHistoryTile(session: session),
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }
}
