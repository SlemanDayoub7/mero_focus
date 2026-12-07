import 'package:flutter/material.dart';

/// Decorative backdrop shown behind the timer only.
///
/// The artwork is deliberately darkened with two gradients so the countdown,
/// task slot and controls keep the same contrast they had on the plain canvas.
/// The centre stays the clearest part of the image, while the top and bottom
/// fade into the app canvas.
class TimerBackground extends StatelessWidget {
  const TimerBackground({super.key});

  static const String _asset = 'assets/images/timer/timer_background.jpg';

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            _asset,
            fit: BoxFit.cover,
            alignment: Alignment.center,
            filterQuality: FilterQuality.medium,
          ),
          // Vertical scrim: strong under the status bar and the controls,
          // light over the middle so the artwork still reads.
          // const DecoratedBox(
          //   decoration: BoxDecoration(
          //     gradient: LinearGradient(
          //       begin: Alignment.topCenter,
          //       end: Alignment.bottomCenter,
          //       colors: [
          //         Color(0xCC0F0F11),
          //         Color(0x4D0F0F11),
          //         Color(0x400F0F11),
          //         Color(0xD90F0F11),
          //       ],
          //       stops: [0.0, 0.3, 0.62, 1.0],
          //     ),
          //   ),
          // ),
          // Soft vignette around the edges.
          // const DecoratedBox(
          //   decoration: BoxDecoration(
          //     gradient: RadialGradient(
          //       center: Alignment.center,
          //       radius: 0.95,
          //       colors: [Color(0x000F0F11), Color(0x8F0F0F11)],
          //       stops: [0.45, 1.0],
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }
}
