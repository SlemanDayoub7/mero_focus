import 'package:flutter/material.dart';

import '../../theme/app_motion.dart';
import 'paper_idle_mark.dart';
import 'paper_nav_destination.dart';
import 'paper_pressed_patch.dart';

/// One tappable slot of the bar: the idle mark, or the pressed patch once the
/// destination is selected. The swap is the only movement.
class PaperNavDestinationTile extends StatelessWidget {
  const PaperNavDestinationTile({
    super.key,
    required this.index,
    required this.destination,
    required this.selected,
    required this.tilt,
    required this.onSelected,
  });

  final int index;
  final PaperNavDestination destination;
  final bool selected;
  final double tilt;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.of(context, AppMotion.base);

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: destination.label,
      // Declared here instead of inferred from the gesture, so the node always
      // carries the action even though its children are excluded.
      onTap: () => onSelected(index),
      excludeSemantics: true,
      child: GestureDetector(
        excludeFromSemantics: true,
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelected(index),
        child: Center(
          child: AnimatedSwitcher(
            duration: duration,
            switchInCurve: AppMotion.press,
            switchOutCurve: AppMotion.exit,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 1.14, end: 1).animate(animation),
                child: child,
              ),
            ),
            child: selected
                ? KeyedSubtree(
                    key: ValueKey<String>('patch-$index'),
                    child: PaperPressedPatch(
                      mark: destination.mark,
                      tilt: tilt,
                      seed: 31 + index * 7,
                    ),
                  )
                : KeyedSubtree(
                    key: const ValueKey<String>('idle'),
                    child: PaperIdleMark(mark: destination.mark),
                  ),
          ),
        ),
      ),
    );
  }
}
