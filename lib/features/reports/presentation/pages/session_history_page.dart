import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/formatting/duration_labels.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../focus/domain/analytics/day_math.dart';
import '../../../focus/domain/analytics/pomodoro_stats.dart';
import '../../../focus/domain/entities/focus_session.dart';
import '../../../focus/domain/entities/session_type.dart';
import '../formatting/date_labels.dart';
import '../formatting/phase_label.dart';
import '../formatting/report_locale.dart';
import '../providers/report_providers.dart';
import '../theme/report_palette.dart';
import '../widgets/common/empty_data_box.dart';
import '../widgets/common/report_status.dart';

enum _TypeFilter { all, focus, breaks }

/// Full session log with search and filters (type, labels, unfinished only).
/// Filters combine with AND; several selected labels combine with OR.
class SessionHistoryPage extends ConsumerStatefulWidget {
  const SessionHistoryPage({super.key});

  @override
  ConsumerState<SessionHistoryPage> createState() => _SessionHistoryPageState();
}

class _DayHeader {
  const _DayHeader(this.day, this.workSeconds);
  final DateTime day;
  final int workSeconds;
}

class _SessionHistoryPageState extends ConsumerState<SessionHistoryPage> {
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
    final sessionsAsync = ref.watch(reportSessionsProvider);
    return Scaffold(
      backgroundColor: context.rc.bg,
      appBar: AppBar(
        backgroundColor: context.rc.bg,
        foregroundColor: context.rc.text,
        elevation: 0,
        title: Text(context.l10n.reportsSessionHistory),
      ),
      body: sessionsAsync.when(
        loading: () => ReportStatus(loading: true, title: l10n.statusLoading),
        error: (error, stackTrace) => ReportStatus(
          title: l10n.errorLoadFailed,
          body: l10n.errorGeneric,
          onRetry: () => retryReports(ref),
        ),
        data: (sessions) => _buildBody(context, sessions),
      ),
    );
  }

  Widget _buildBody(BuildContext context, List<FocusSession> sessions) {
    final l10n = context.l10n;
    final sorted = [...sessions]
      ..sort((a, b) => b.startTime.compareTo(a.startTime));
    final filtered = sorted.where(_matches).toList();

    // Flatten into day headers and sessions for a lazy ListView.
    final workSecondsByDay = <DateTime, int>{};
    for (final s in filtered) {
      if (s.sessionType != SessionType.work) continue;
      final day = startOfDay(s.startTime);
      workSecondsByDay[day] =
          (workSecondsByDay[day] ?? 0) + s.actualDuration.inSeconds;
    }
    final rows = <Object>[];
    DateTime? currentDay;
    for (final s in filtered) {
      final day = startOfDay(s.startTime);
      if (currentDay != day) {
        rows.add(_DayHeader(day, workSecondsByDay[day] ?? 0));
        currentDay = day;
      }
      rows.add(s);
    }

    // Most-used labels first so the chips stay short.
    final labelSeconds = <String, int>{};
    for (final s in sessions) {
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
              _chip(
                context.l10n.reportsAll,
                _type == _TypeFilter.all,
                () => setState(() => _type = _TypeFilter.all),
              ),
              _chip(
                context.l10n.reportsFilterFocus,
                _type == _TypeFilter.focus,
                () => setState(() => _type = _TypeFilter.focus),
              ),
              _chip(
                context.l10n.reportsFilterBreak,
                _type == _TypeFilter.breaks,
                () => setState(() => _type = _TypeFilter.breaks),
              ),
              _chip(
                context.l10n.reportsFilterUnfinished,
                _onlyUnfinished,
                () => setState(() => _onlyUnfinished = !_onlyUnfinished),
              ),
              for (final label in labels.take(12))
                _chip(
                  label.isEmpty ? l10n.reportUntitled : label,
                  _labels.contains(label),
                  () => setState(() {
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
          child: rows.isEmpty
              ? Center(
                  child: EmptyDataBox(
                    label: context.l10n.reportsNoMatchingSessions,
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  itemCount: rows.length,
                  itemBuilder: (context, index) {
                    final row = rows[index];
                    if (row is _DayHeader) return _headerRow(context, row);
                    return _sessionRow(context, row as FocusSession);
                  },
                ),
        ),
      ],
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        backgroundColor: context.rc.cardElevated,
        selectedColor: context.rc.accent.withValues(alpha: 0.3),
        side: BorderSide(
          color: selected ? context.rc.accent : context.rc.border,
        ),
        labelStyle: TextStyle(
          color: selected ? context.rc.text : context.rc.textMuted,
        ),
      ),
    );
  }

  Widget _headerRow(BuildContext context, _DayHeader header) {
    final day = header.day;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${weekdayFull(context.reportLocale, weekdayIndex(day))} '
              '${day.day} ${monthName(context.reportLocale, day.month)} ${day.year}',
              style: AppTypography.body.copyWith(
                color: context.rc.text,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            Duration(seconds: header.workSeconds).labelOf(context),
            style: AppTypography.caption.copyWith(color: context.rc.accent),
          ),
        ],
      ),
    );
  }

  Widget _sessionRow(BuildContext context, FocusSession s) {
    final isWork = s.sessionType == SessionType.work;
    final typeColor = switch (s.sessionType) {
      SessionType.work => context.rc.accent,
      SessionType.shortBreak => context.rc.accentAlt,
      SessionType.longBreak => context.rc.success,
    };
    final unfinished = isWork && !s.completed;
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
          s.label.isEmpty ? phaseLabel(s.sessionType, context.l10n) : s.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.body.copyWith(color: context.rc.text),
        ),
        subtitle: Text(
          unfinished
              ? context.l10n.reportsSessionUnfinished(
                  timeOfDayLabel(context.l10n, s.startTime),
                  s.completionPercentage,
                )
              : timeOfDayLabel(context.l10n, s.startTime),
          style: AppTypography.caption.copyWith(
            color: unfinished ? context.rc.warning : context.rc.textMuted,
          ),
        ),
        trailing: Text(
          s.actualDuration.labelOf(context),
          style: AppTypography.caption.copyWith(color: context.rc.textMuted),
        ),
      ),
    );
  }
}
