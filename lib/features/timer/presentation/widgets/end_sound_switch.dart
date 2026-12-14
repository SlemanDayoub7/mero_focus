import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../controllers/timer_extras_settings.dart';
import '../controllers/timer_settings_actions.dart';

/// Only the timer-specific sound switch stays here; ambience and background
/// are chosen from Settings.
class EndSoundSwitch extends ConsumerWidget {
  const EndSoundSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final enabled = ref.watch(timerExtrasProvider).endSoundEnabled;

    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(l10n.soundEndTimer),
      value: enabled,
      onChanged: (value) => unawaited(
        runTimerSettingsAction(
          context,
          () =>
              ref.read(timerExtrasProvider.notifier).setEndSoundEnabled(value),
        ),
      ),
    );
  }
}
