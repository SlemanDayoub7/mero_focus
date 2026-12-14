import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mero_focus/core/widgets/app_scaffold.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../focus/domain/entities/session_type.dart';
import '../../domain/entities/timer_snapshot.dart';
import '../controllers/pomodoro_timer_controller.dart';
import '../controllers/timer_actions.dart';
import '../controllers/timer_settings_actions.dart';
import '../sheets/task_picker_sheet.dart';
import '../widgets/compact_timer_controls.dart';
import '../widgets/pomodoro_timer_display.dart';
import '../widgets/timer_background.dart';
import '../widgets/timer_header.dart';
import '../widgets/timer_theme.dart';

/// Immersive full-screen timer: system bars hidden, large countdown, only the
/// essential buttons. Tap the exit button to return.
///
/// Layout: the timer is in the exact centre; the header (phase + task) is
/// centred in the space above it and the buttons in the space below it. Both
/// zones are `Expanded` with equal flex, so the elements are spread evenly
/// over the screen and nothing moves when the secondary button appears.
class TimerFullscreenPage extends ConsumerStatefulWidget {
  const TimerFullscreenPage({super.key});

  @override
  ConsumerState<TimerFullscreenPage> createState() =>
      _TimerFullscreenPageState();
}

class _TimerFullscreenPageState extends ConsumerState<TimerFullscreenPage> {
  @override
  void initState() {
    super.initState();
    unawaited(
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky),
    );
  }

  @override
  void dispose() {
    unawaited(
      SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: SystemUiOverlay.values,
      ),
    );
    super.dispose();
  }

  void _pickTask() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const TaskPickerSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final snapshot = ref.watch(pomodoroTimerProvider);
    final controller = ref.read(pomodoroTimerProvider.notifier);
    final actions = buildTimerActions(snapshot, controller, l10n);

    final phaseLabel = switch (snapshot.phase) {
      SessionType.work => l10n.pomodoroWork,
      SessionType.shortBreak => l10n.pomodoroShortBreak,
      SessionType.longBreak => l10n.pomodoroLongBreak,
    };
    final canEdit =
        snapshot.status == TimerStatus.idle || snapshot.isBreakOffer;

    return TimerTheme(
      child: AppScaffold(
        // Immersive mode: SafeArea's top inset was leaving a black strip.
        applySafeArea: false,
        appBar: null,
        background: const TimerBackground(),
        body: LayoutBuilder(
          builder: (context, box) {
            final timerSize = math.min(
              math.min(box.maxWidth - AppSpacing.md * 2, 400.0),
              box.maxHeight * 0.46,
            );
            final headerWidth = math.min(
              box.maxWidth - AppSpacing.md * 2,
              420.0,
            );

            return Stack(
              children: [
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    child: Column(
                      children: [
                        // Above the timer: same phase + task header as the tab,
                        // anchored to the timer's top edge.
                        Expanded(
                          child: Align(
                            alignment: Alignment.center,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.sm,
                              ),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: headerWidth,
                                ),
                                child: TimerHeader(
                                  phase: snapshot.phase,
                                  phaseLabel: phaseLabel,
                                  roundLabel: l10n.timerRound(
                                    snapshot.completedRounds + 1,
                                  ),
                                  onPickTask: _pickTask,
                                ),
                              ),
                            ),
                          ),
                        ),

                        // The timer, always in the exact centre.
                        PomodoroTimerDisplay(
                          snapshot: snapshot,
                          size: timerSize,
                          onTap: canEdit
                              ? () => unawaited(
                                  editPhaseDuration(
                                    context,
                                    ref,
                                    snapshot.phase,
                                    phaseLabel,
                                  ),
                                )
                              : null,
                        ),

                        // Below the timer: compact buttons side by side, in a
                        // fixed-height row so nothing shifts.
                        Expanded(
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: CompactTimerControls(
                                primaryLabel: actions.primaryLabel,
                                primaryIcon: actions.primaryIcon,
                                onPrimary: actions.onPrimary,
                                secondaryLabel: actions.secondaryLabel,
                                onSecondary: actions.onSecondary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.topEnd,
                  child: IconButton(
                    tooltip: l10n.timerExitFullscreen,
                    icon: const Icon(Icons.fullscreen_exit),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
