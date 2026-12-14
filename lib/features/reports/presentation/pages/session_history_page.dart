import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../providers/report_providers.dart';
import '../theme/report_palette.dart';
import '../widgets/common/report_status.dart';
import '../widgets/history/session_history_body.dart';

/// Full session log with search and filters (type, labels, unfinished only).
/// Filters combine with AND; several selected labels combine with OR.
class SessionHistoryPage extends ConsumerWidget {
  const SessionHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
        data: (sessions) => SessionHistoryBody(sessions: sessions),
      ),
    );
  }
}
