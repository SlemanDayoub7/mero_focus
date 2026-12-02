import 'package:animated_flip_counter/animated_flip_counter.dart';
import 'package:animated_progress/animated_progress.dart';
import 'package:flutter/material.dart';
import 'package:sleek_circular_slider/sleek_circular_slider.dart';

import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/timer_style.dart';

/// Renders one timer style. The arc look and its smooth motion come from
/// `sleek_circular_slider` (progress-bar mode), and the countdown digits flip
/// via `animated_flip_counter`. The same widget drives the real timer and the
/// previews in the style picker.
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
    final ink = scheme.onSurface;
    final track = ink.withValues(alpha: 0.10);
    final value = progress.clamp(0.0, 1.0);

    final digits = ExcludeSemantics(
      child: _FlipTime(time: time, size: size, ink: ink, scale: 0.225),
    );

    return RepaintBoundary(
      child: SizedBox.square(
        dimension: size,
        child: switch (style) {
          TimerStyle.arc => SleekCircularSlider(
            appearance: CircularSliderAppearance(
              size: size,
              startAngle: 270,
              angleRange: 360,
              animationEnabled: true,
              customWidths: CustomSliderWidths(
                progressBarWidth: size * 0.018,
                trackWidth: size * 0.018,
                handlerSize: 0,
              ),
              customColors: CustomSliderColors(
                trackColor: track,
                progressBarColor: accent,
                hideShadow: true,
              ),
            ),
            min: 0,
            max: 1,
            initialValue: value,
            innerWidget: (_) => digits,
          ),
          TimerStyle.bar => _BarStyle(
            time: time,
            value: value,
            accent: accent,
            ink: ink,
            track: track,
            size: size,
          ),
        },
      ),
    );
  }
}

/// Big centred digits with a slim glowing linear bar underneath.
class _BarStyle extends StatelessWidget {
  const _BarStyle({
    required this.time,
    required this.value,
    required this.accent,
    required this.ink,
    required this.track,
    required this.size,
  });

  final String time;
  final double value;
  final Color accent;
  final Color ink;
  final Color track;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _FlipTime(time: time, size: size, ink: ink, scale: 0.25),
        SizedBox(height: size * 0.10),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: size * 0.06),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(50),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.35),
                  blurRadius: size * 0.03,
                ),
              ],
            ),
            child: LinearProgress(
              value: value,
              height: size * 0.022,
              valueColor: accent,
              backgroundColor: track,
              borderRadius: 50,
              duration: const Duration(seconds: 1),
              curve: Curves.linear,
            ),
          ),
        ),
      ],
    );
  }
}

/// Countdown digits (MM:SS) rendered as two flip counters split by a colon, so
/// each second the seconds digit flips smoothly.
class _FlipTime extends StatelessWidget {
  const _FlipTime({
    required this.time,
    required this.size,
    required this.ink,
    required this.scale,
  });

  final String time;
  final double size;
  final Color ink;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final parts = time.split(':');
    final minutes = int.tryParse(parts.isNotEmpty ? parts[0] : '0') ?? 0;
    final seconds = int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0;

    final style = AppTypography.display.copyWith(
      fontSize: size * scale,
      fontWeight: FontWeight.w700,
      height: 1,
      letterSpacing: -1,
      color: ink,
    );

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.ltr,
        children: [
          AnimatedFlipCounter(
            value: minutes,
            wholeDigits: 2,
            duration: const Duration(milliseconds: 400),
            curve: Curves.linear,
            textStyle: style,
          ),
          Text(':', style: style),
          AnimatedFlipCounter(
            value: seconds,
            wholeDigits: 2,
            duration: const Duration(milliseconds: 400),
            curve: Curves.linear,
            textStyle: style,
          ),
        ],
      ),
    );
  }
}