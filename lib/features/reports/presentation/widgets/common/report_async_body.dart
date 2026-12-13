import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/l10n/l10n_context.dart';
import '../../../../focus/domain/entities/focus_session.dart';
import '../../../../focus/domain/entities/planner_preferences.dart';
import '../../../../focus/presentation/providers/focus_providers.dart';
import '../../providers/report_providers.dart';
import 'report_status.dart';

typedef ReportBodyBuilder =
    Widget Function(
      BuildContext context,
      List<FocusSession> sessions,
      PlannerPreferences preferences,
    );

/// Handles loading and error states once, then hands the loaded sessions and
/// preferences to [builder]. Every report section is built through this.
class ReportAsyncBody extends ConsumerWidget {
  const ReportAsyncBody({super.key, required this.builder});

  final ReportBodyBuilder builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final sessionsAsync = ref.watch(reportSessionsProvider);
    final preferencesAsync = ref.watch(plannerPreferencesProvider);

    final sources = <AsyncValue<Object>>[sessionsAsync, preferencesAsync];
    if (sources.any((value) => value.hasError)) {
      return ReportStatus(
        title: l10n.errorLoadFailed,
        body: l10n.errorGeneric,
        onRetry: () => retryReports(ref),
      );
    }
    if (sources.any((value) => !value.hasValue)) {
      return ReportStatus(loading: true, title: l10n.statusLoading);
    }
    return builder(context, sessionsAsync.value!, preferencesAsync.value!);
  }
}
