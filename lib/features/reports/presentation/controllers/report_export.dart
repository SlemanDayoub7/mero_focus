import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../focus/domain/analytics/pomodoro_stats.dart';
import '../../../focus/domain/entities/focus_session.dart';
import '../../../focus/domain/entities/planner_preferences.dart';
import '../../../focus/domain/entities/stat_range.dart';
import '../../../focus/presentation/providers/focus_providers.dart';
import '../../data/render/report_image_renderer.dart';
import '../../data/render/report_pdf_document.dart';
import '../formatting/report_pdf_data_builder.dart';

/// Builds a designed one-page PDF of the Pomodoro report for [range] and
/// opens the system share sheet (WhatsApp, Drive, save to files, ...).
Future<void> exportReportPdf(
  BuildContext context,
  WidgetRef ref,
  StatRange range,
) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);

  void showFailure() {
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.reportExportFailed),
        action: SnackBarAction(
          label: l10n.actionRetry,
          onPressed: () {
            if (context.mounted) {
              unawaited(exportReportPdf(context, ref, range));
            }
          },
        ),
      ),
    );
  }

  final sessionsAsync = ref.read(focusSessionsProvider);
  final prefsAsync = ref.read(plannerPreferencesProvider);
  if (sessionsAsync is! AsyncData<List<FocusSession>> ||
      prefsAsync is! AsyncData<PlannerPreferences>) {
    showFailure();
    return;
  }

  final loading = SnackBar(
    content: Row(
      children: [
        const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(l10n.statusLoading)),
      ],
    ),
    duration: const Duration(days: 1),
  );
  messenger.showSnackBar(loading);

  try {
    final prefs = prefsAsync.value;
    final data = buildReportPdfData(
      context,
      stats: PomodoroStats(
        sessionsAsync.value,
        dailyGoalMinutes: prefs.dailyGoalMinutes,
      ),
      prefs: prefs,
      range: range,
      now: DateTime.now(),
    );

    final png = await ReportImageRenderer.renderPng(data);
    final bytes = await ReportPdfDocument.build(png);

    await Printing.sharePdf(bytes: bytes, filename: 'mero_focus_report.pdf');
    messenger.clearSnackBars();
  } catch (_) {
    showFailure();
  }
}
