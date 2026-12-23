import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/l10n_context.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_spacing.dart';
import '../../features/focus/domain/entities/session_type.dart';
import '../../features/focus/presentation/providers/study_context_providers.dart';
import '../../features/planner/presentation/widgets/focus_start_button.dart';
import '../../features/timer/domain/entities/timer_snapshot.dart';
import '../../features/timer/presentation/controllers/pomodoro_timer_controller.dart';
import 'focus_launcher.dart';

/// The focus action in the top-right corner of an active task card.
///
/// While a focus session runs on this task it shows a gently pulsing clock
/// that opens the Timer tab. When the timer is paused, idle or on a break it
/// falls back to the play button; tapping it resumes a paused session (keeping
/// its subtask) or starts a new one.
class TaskFocusAction extends ConsumerWidget {
  const TaskFocusAction({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // Only status and phase matter here, so timer ticks never rebuild the
    // button; the pulse runs on its own animation controller.
    final (status, phase) = ref.watch(
      pomodoroTimerProvider.select((s) => (s.status, s.phase)),
    );
    final subtask = ref.watch(activeSubtaskProvider);

    if (status == TimerStatus.running && phase == SessionType.work) {
      final tooltip = subtask == null
          ? l10n.taskRunningNow
          : l10n.taskRunningSubtask(subtask.name);
      return _PulseClockButton(
        tooltip: tooltip,
        onPressed: () => showTimer(ref, Navigator.of(context)),
      );
    }

    // A paused session keeps its subtask when resumed from the card.
    final resumeSubtaskId =
        status == TimerStatus.paused && phase == SessionType.work
        ? subtask?.id
        : null;
    return FocusStartButton(
      tooltip: l10n.taskStartFocus,
      onPressed: () => unawaited(
        startFocusOnTask(context, ref, taskId, subtaskId: resumeSubtaskId),
      ),
      size: 36,
    );
  }
}

/// Same footprint as [FocusStartButton] so the header never shifts, with an
/// accent clock that pulses while the session is live.
class _PulseClockButton extends StatelessWidget {
  const _PulseClockButton({required this.tooltip, required this.onPressed});

  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: const _PulseClockIcon(),
      style: IconButton.styleFrom(
        backgroundColor: colors.primaryContainer,
        foregroundColor: colors.primary,
        minimumSize: const Size.square(36),
        maximumSize: const Size.square(36),
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusInner),
          side: BorderSide(color: colors.primary.withValues(alpha: 0.45)),
        ),
      ),
    );
  }
}

/// A fixed clock icon with a slow looping pulse ring; it stays a static accent
/// clock when the platform asks for reduced motion.
///
/// The loop is driven by one [AnimationController] and only the ring repaints
/// through [CustomPainter.repaint], so nothing rebuilds on a frame and the
/// clock itself never moves.
class _PulseClockIcon extends StatefulWidget {
  const _PulseClockIcon();

  @override
  State<_PulseClockIcon> createState() => _PulseClockIconState();
}

class _PulseClockIconState extends State<_PulseClockIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _controller.stop();
      _controller.value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return SizedBox.square(
      dimension: 32,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _PulseRingPainter(progress: _controller, color: color),
            ),
          ),
          const Icon(Icons.access_time_rounded, size: 18),
        ],
      ),
    );
  }
}

/// A thin ring that expands and fades once per loop, painted without rebuilding
/// any widget.
class _PulseRingPainter extends CustomPainter {
  _PulseRingPainter({required this.progress, required this.color})
    : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final radius = 10 + 4 * t;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..color = color.withValues(alpha: (1 - t) * 0.55);
    canvas.drawCircle(size.center(Offset.zero), radius, paint);
  }

  @override
  bool shouldRepaint(covariant _PulseRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
