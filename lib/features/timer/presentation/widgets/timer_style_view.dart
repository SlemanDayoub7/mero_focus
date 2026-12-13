import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/collage/paper_number.dart';
import '../../../../core/widgets/collage/paper_progress.dart';
import '../../domain/entities/timer_style.dart';

/// Renders one timer style.
///
/// Both styles are built from the collage language instead of a generic
/// progress widget: the countdown is a row of cut paper digits with a hard
/// salmon under-print, and the progress is either a hand-drawn ring or a torn
/// strip of paper. The same widget drives the real timer and the previews in
/// the style picker, so the picker is an honest sample of the timer.
class TimerStyleView extends StatelessWidget {
  const TimerStyleView({
    super.key,
    required this.style,
    required this.time,
    required this.progress,
    required this.running,
    required this.accent,
    required this.size,
  });

  final TimerStyle style;

  /// Already formatted, e.g. "25:00".
  final String time;

  /// 0..1, how much of the phase has elapsed.
  final double progress;

  final bool running;
  final Color accent;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final track = scheme.onSurface.withValues(alpha: 0.14);
    final value = progress.clamp(0.0, 1.0);

    return RepaintBoundary(
      child: SizedBox.square(
        dimension: size,
        child: switch (style) {
          TimerStyle.arc => Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.all(size * 0.022),
                  child: SquiggleProgressRing(
                    progress: value,
                    color: accent,
                    track: track,
                    strokeWidth: size * 0.021,
                    seed: 7,
                  ),
                ),
              ),
              _PaperTime(
                time: time,
                size: size,
                scale: 0.215,
                accent: accent,
                resting: !running,
              ),
            ],
          ),
          TimerStyle.bar => _BarStyle(
            time: time,
            value: value,
            accent: accent,
            track: track,
            size: size,
            running: running,
          ),
        },
      ),
    );
  }
}

/// Countdown digits followed by the torn strip that fills as time passes.
class _BarStyle extends StatelessWidget {
  const _BarStyle({
    required this.time,
    required this.value,
    required this.accent,
    required this.track,
    required this.size,
    required this.running,
  });

  final String time;
  final double value;
  final Color accent;
  final Color track;
  final double size;
  final bool running;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _PaperTime(
          time: time,
          size: size,
          scale: 0.235,
          accent: accent,
          resting: !running,
        ),
        SizedBox(height: size * 0.085),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: size * 0.09),
          child: TornProgressBar(
            progress: value,
            color: accent,
            track: track,
            height: (size * 0.036).clamp(7.0, 12.0),
            seed: 17,
          ),
        ),
      ],
    );
  }
}

/// The countdown as printed paper.
///
/// The digits keep the warm paper-white ink of the artwork with a salmon
/// under-print, so the timer reads as a cut-out rather than a glowing display.
/// A paused timer is not recoloured, just printed a little fainter.
class _PaperTime extends StatelessWidget {
  const _PaperTime({
    required this.time,
    required this.size,
    required this.scale,
    required this.accent,
    required this.resting,
  });

  final String time;
  final double size;
  final double scale;
  final Color accent;
  final bool resting;

  @override
  Widget build(BuildContext context) {
    final fontSize = size * scale;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: PaperNumber(
        time,
        fontSize: fontSize,
        ink: resting
            ? AppColors.paperInk.withValues(alpha: 0.62)
            : AppColors.paperInk,
        shade: accent.withValues(alpha: resting ? 0.5 : 1),
        shadowOffset: Offset(fontSize * 0.012, fontSize * 0.045),
        seed: 11,
        animate: true,
      ),
    );
  }
}
