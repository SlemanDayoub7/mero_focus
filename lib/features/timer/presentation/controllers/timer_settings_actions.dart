import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/widgets/minutes_picker_dialog.dart';
import '../../../focus/domain/entities/session_type.dart';
import '../../../focus/presentation/controllers/focus_actions.dart';
import '../../../focus/presentation/providers/focus_providers.dart';

/// Runs a settings write and reports failures in plain language with a retry
/// action, instead of letting an `unawaited` future fail silently.
Future<void> runTimerSettingsAction(
  BuildContext context,
  Future<void> Function() action,
) async {
  try {
    await action();
  } catch (error, stackTrace) {
    debugPrint('Timer settings action failed: $error\n$stackTrace');
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    final l10n = context.l10n;
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.errorGeneric),
        action: SnackBarAction(
          label: l10n.actionRetry,
          onPressed: () => unawaited(runTimerSettingsAction(context, action)),
        ),
      ),
    );
  }
}

/// Opens the wheel picker for one phase and stores the result. The timer
/// controller listens to the preferences stream and refreshes the idle
/// countdown by itself.
Future<void> editPhaseDuration(
  BuildContext context,
  WidgetRef ref,
  SessionType phase,
  String label,
) async {
  await runTimerSettingsAction(context, () async {
    final prefs = await ref.read(plannerPreferencesProvider.future);
    if (!context.mounted) return;

    final current = switch (phase) {
      SessionType.work => prefs.focusDuration,
      SessionType.shortBreak => prefs.shortBreakDuration,
      SessionType.longBreak => prefs.longBreakDuration,
    };
    final minutes = await showMinutesPicker(
      context,
      title: label,
      initialMinutes: current.inMinutes,
    );
    if (minutes == null || !context.mounted) return;

    final duration = Duration(minutes: minutes);
    final next = switch (phase) {
      SessionType.work => prefs.copyWith(focusDuration: duration),
      SessionType.shortBreak => prefs.copyWith(shortBreakDuration: duration),
      SessionType.longBreak => prefs.copyWith(longBreakDuration: duration),
    };
    await ref.read(focusActionsProvider).savePreferences(next);
  });
}
