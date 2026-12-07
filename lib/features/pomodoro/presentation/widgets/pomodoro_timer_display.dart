import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mero_focus/core/di/core_providers.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../domain/entities/timer_snapshot.dart';
import '../controllers/timer_style_provider.dart';
import 'timer_style_view.dart';

/// Countdown display. The look (gradient ring, arc, spinner or bar, including
/// the digits) comes from [timerStyleProvider]; this widget only formats the
/// snapshot, handles the tap and cross-fades between styles. The smooth motion
/// is provided by the `animated_progress` shapes inside [TimerStyleView].
class PomodoroTimerDisplay extends ConsumerWidget {
  const PomodoroTimerDisplay({
    super.key,
    required this.snapshot,
    this.onTap,
    this.size = 260,
  });

  final TimerSnapshot snapshot;
  final VoidCallback? onTap;

  /// Diameter of the timer; everything inside scales with it.
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = ref.watch(timerStyleProvider);
    final accent = ref.watch(primaryAccentProvider).color;

    final totalSeconds = snapshot.remaining.inSeconds;
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    final time =
        '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';

    final planned = (snapshot.elapsed + snapshot.remaining).inSeconds;
    final progress = planned <= 0
        ? 0.0
        : (snapshot.elapsed.inSeconds / planned).clamp(0.0, 1.0);

    final running = snapshot.status == TimerStatus.running;

    final accessibleLabel = onTap == null
        ? time
        : '$time, ${context.l10n.focusPrimaryHint}';

    return Semantics(
      label: accessibleLabel,
      button: onTap != null,
      onTap: onTap,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                child: TimerStyleView(
                  key: ValueKey(style),
                  style: style,
                  time: time,
                  progress: progress,
                  running: running,
                  accent: accent,
                  size: size,
                ),
              ),
              Center(
                child: SizedBox.square(
                  dimension: size * 0.6,
                  child: InkWell(
                    onTap: onTap,
                    customBorder: const CircleBorder(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
