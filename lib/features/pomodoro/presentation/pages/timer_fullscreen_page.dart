import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mero_focus/core/widgets/app_scaffold.dart';
import 'package:mero_focus/core/widgets/app_text.dart';
import 'package:mero_focus/features/pomodoro/presentation/widgets/app_background.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/session_type.dart';
import '../controllers/planner_providers.dart';
import '../controllers/pomodoro_timer_controller.dart';
import '../controllers/timer_actions.dart';
import '../widgets/compact_timer_controls.dart';
import '../widgets/pomodoro_timer_display.dart';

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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final snapshot = ref.watch(pomodoroTimerProvider);
    final controller = ref.read(pomodoroTimerProvider.notifier);
    final activeTask = ref.watch(activeTaskProvider);
    final actions = buildTimerActions(snapshot, controller, l10n);

    final phaseLabel = switch (snapshot.phase) {
      SessionType.work => l10n.pomodoroWork,
      SessionType.shortBreak => l10n.pomodoroShortBreak,
      SessionType.longBreak => l10n.pomodoroLongBreak,
    };

    return AppScaffold(
      transparentBackground: true,
      // Immersive mode: SafeArea's top inset was leaving a black strip.
      applySafeArea: false,
      appBar: null,
      body: AppBackground(
        target: BackgroundTarget.timer,
        child: LayoutBuilder(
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
                      //  vertical: AppSpacing.lg,
                    ),
                    child: Column(
                      children: [
                        // Above the timer: phase + task, centred in the zone.
                        Expanded(
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: headerWidth,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AppText(
                                      phaseLabel,
                                      variant: AppTextVariant.heading,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (activeTask != null)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          top: AppSpacing.xs,
                                        ),
                                        child: AppText(
                                          activeTask.title,
                                          variant: AppTextVariant.heading,
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),

                        // The timer, always in the exact centre.
                        PomodoroTimerDisplay(
                          snapshot: snapshot,
                          size: timerSize,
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
