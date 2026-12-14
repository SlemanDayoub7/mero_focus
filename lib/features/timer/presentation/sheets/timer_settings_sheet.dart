import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../focus/domain/entities/planner_preferences.dart';
import '../../../focus/domain/entities/session_type.dart';
import '../../../focus/presentation/controllers/focus_actions.dart';
import '../../../focus/presentation/providers/focus_providers.dart';
import '../controllers/timer_settings_actions.dart';
import '../widgets/end_sound_switch.dart';
import '../widgets/timer_duration_tile.dart';

/// Timer settings: focus / short break / long break durations and how many
/// rounds pass before a long break.
class TimerSettingsSheet extends ConsumerWidget {
  const TimerSettingsSheet({super.key});

  static const int _maxRounds = 12;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final prefsAsync = ref.watch(plannerPreferencesProvider);

    if (prefsAsync is! AsyncData<PlannerPreferences>) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.statusLoading,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      );
    }
    final prefs = prefsAsync.value;

    void setRounds(int value) {
      unawaited(
        runTimerSettingsAction(
          context,
          () => ref
              .read(focusActionsProvider)
              .savePreferences(prefs.copyWith(roundsBeforeLongBreak: value)),
        ),
      );
    }

    final fewerRounds = prefs.roundsBeforeLongBreak - 1;
    final moreRounds = prefs.roundsBeforeLongBreak + 1;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.timerSettings,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            TimerDurationTile(
              label: l10n.pomodoroWork,
              value: prefs.focusDuration,
              onTap: () => unawaited(
                editPhaseDuration(
                  context,
                  ref,
                  SessionType.work,
                  l10n.pomodoroWork,
                ),
              ),
            ),
            TimerDurationTile(
              label: l10n.pomodoroShortBreak,
              value: prefs.shortBreakDuration,
              onTap: () => unawaited(
                editPhaseDuration(
                  context,
                  ref,
                  SessionType.shortBreak,
                  l10n.pomodoroShortBreak,
                ),
              ),
            ),
            TimerDurationTile(
              label: l10n.pomodoroLongBreak,
              value: prefs.longBreakDuration,
              onTap: () => unawaited(
                editPhaseDuration(
                  context,
                  ref,
                  SessionType.longBreak,
                  l10n.pomodoroLongBreak,
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.timerLongBreakEvery,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                IconButton(
                  // The target value is a meaningful, localised label for
                  // the icon-only control.
                  tooltip: '${l10n.timerLongBreakEvery}: $fewerRounds',
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: prefs.roundsBeforeLongBreak > 1
                      ? () => setRounds(fewerRounds)
                      : null,
                ),
                Text(
                  '${prefs.roundsBeforeLongBreak}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                IconButton(
                  tooltip: '${l10n.timerLongBreakEvery}: $moreRounds',
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: prefs.roundsBeforeLongBreak < _maxRounds
                      ? () => setRounds(moreRounds)
                      : null,
                ),
              ],
            ),
            const Divider(height: AppSpacing.xl),
            const EndSoundSwitch(),
          ],
        ),
      ),
    );
  }
}
