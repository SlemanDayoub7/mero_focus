import 'package:flutter/material.dart';

import '../../../../core/widgets/collage/collage_backdrop.dart';

/// The collage backdrop of the timer screen.
///
/// The timer is the one screen where the artwork must not compete with the
/// countdown, so the collage is a **still print**: one fixed resting
/// separation, no assembly movement, no drift. The digits and the ring are the
/// only things that change.
class TimerBackground extends StatelessWidget {
  const TimerBackground({super.key});

  /// Slightly lifted off the flat sheet, the way a poster is pasted down.
  static const double _separation = 0.16;

  @override
  Widget build(BuildContext context) {
    return const CollageBackdrop(
      separation: _separation,
      breathing: false,
      animate: false,
    );
  }
}
