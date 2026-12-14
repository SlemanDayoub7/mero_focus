import 'package:flutter/material.dart';

/// Barely-there darkening under the status bar and the controls. The middle of
/// the screen stays untouched so the artwork still reads.
class CollageScrim extends StatelessWidget {
  const CollageScrim({super.key});

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              Color(0x330A0A0A),
              Color(0x000A0A0A),
              Color(0x000A0A0A),
              Color(0x400A0A0A),
            ],
            stops: <double>[0, 0.16, 0.74, 1],
          ),
        ),
      ),
    );
  }
}
