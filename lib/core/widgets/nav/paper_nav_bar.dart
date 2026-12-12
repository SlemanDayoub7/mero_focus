import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../collage/paper_surface.dart';
import 'paper_nav_icon.dart';
import 'paper_nav_icons.dart';

/// One destination of a [PaperNavBar]: a mark plus the words a screen reader
/// announces. The bar itself shows no labels - the mark carries the meaning.
class PaperNavDestination {
  const PaperNavDestination({required this.mark, required this.label});

  final PaperNavMark mark;
  final String label;
}

/// The bottom bar of the app, cut from the same sheet as everything else.
///
/// Instead of a Material bar with a straight hairline, the strip is a piece of
/// charcoal paper whose **top edge is torn by hand**, with a two-colour print
/// of that same edge bleeding above it (salmon, then deep salmon, then the
/// charcoal strip itself) - the identity's misregistered print, no blur
/// anywhere.
///
/// The selected tab is *pressed*: a torn salmon patch with a hard
/// under-print, tilted a degree or two, and the mark cut out of it in
/// near-black. Selecting a tab lays that patch down with one short movement
/// ([AppMotion.press]) and nothing else moves. With reduced motion requested
/// the change is instant.
class PaperNavBar extends StatelessWidget {
  const PaperNavBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.destinations,
    this.height = 72,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<PaperNavDestination> destinations;

  /// Height of the strip above the gesture/navigation inset.
  final double height;

  /// Each patch is pressed slightly off-square, the same way every time, so a
  /// tab never changes its tilt while you are on it.
  static const List<double> _tilt = <double>[-1.6, 1.2, -1.2, 1.5];

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.paddingOf(context).bottom;
    final count = destinations.length;
    assert(selectedIndex >= 0 && selectedIndex < count, 'tab out of range');

    return SizedBox(
      height: height + inset,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const IgnorePointer(
            child: CustomPaint(painter: _TornStripPainter()),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: height,
            child: Row(
              children: <Widget>[
                for (var i = 0; i < count; i++)
                  Expanded(
                    child: _Destination(
                      index: i,
                      destination: destinations[i],
                      selected: i == selectedIndex,
                      tilt: _tilt[i % _tilt.length],
                      onSelected: onSelected,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Destination extends StatelessWidget {
  const _Destination({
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
                    child: _PressedPatch(
                      mark: destination.mark,
                      tilt: tilt,
                      seed: 31 + index * 7,
                    ),
                  )
                : KeyedSubtree(
                    key: const ValueKey<String>('idle'),
                    child: _IdleMark(mark: destination.mark),
                  ),
          ),
        ),
      ),
    );
  }
}

/// The salmon patch the selected mark sits on.
class _PressedPatch extends StatelessWidget {
  const _PressedPatch({
    required this.mark,
    required this.tilt,
    required this.seed,
  });

  final PaperNavMark mark;
  final double tilt;
  final int seed;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: tilt * math.pi / 180,
      child: PaperPatch(
        color: AppColors.paper,
        shadowColor: AppColors.paperShade,
        shadowOffset: const Offset(3, 3),
        edge: 2.6,
        padding: EdgeInsets.zero,
        seed: seed,
        child: SizedBox.square(
          dimension: 50,
          child: Center(
            child: PaperNavIcon(
              mark: mark,
              color: AppColors.onAccent,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}

/// An unselected mark, quiet on the charcoal strip.
class _IdleMark extends StatelessWidget {
  const _IdleMark({required this.mark});

  final PaperNavMark mark;

  @override
  Widget build(BuildContext context) {
    return PaperNavIcon(mark: mark, color: AppColors.inkMuted, size: 26);
  }
}

/// The strip of paper the whole bar is cut from.
///
/// The top edge wanders a little and occasionally bites deeper, like a blade
/// pulled through a sheet; behind it two misregistered prints of the same edge
/// show as a salmon line with a deep salmon shadow.
class _TornStripPainter extends CustomPainter {
  const _TornStripPainter();

  static const Color _field = AppColors.card;
  static const Color _print = AppColors.paper;
  static const Color _printShade = AppColors.paperShade;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final strip = _tornStrip(size);

    canvas
      ..drawPath(strip.shift(const Offset(-2.5, -3)), Paint()..color = _print)
      ..drawPath(strip.shift(const Offset(-1, -1.5)), Paint()..color = _printShade)
      ..drawPath(strip, Paint()..color = _field);
  }

  /// A rectangle whose top edge is cut by hand rather than ruled.
  Path _tornStrip(Size size) {
    final rnd = math.Random(9);
    final steps = math.max(24, (size.width / 9).round());
    final path = Path()..moveTo(0, size.height);

    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      // Two slow waves keep the cut from looking like a saw, the random bite
      // keeps it from looking like a curve.
      final drift = math.sin(t * 21.7) * 1.5 + math.sin(t * 9.3 + 1.1) * 1.1;
      final bite = rnd.nextDouble() < 0.13
          ? rnd.nextDouble() * 2.6
          : rnd.nextDouble() * 0.8;
      path.lineTo(size.width * t, 4 + drift + bite);
    }

    return path
      ..lineTo(size.width, size.height)
      ..close();
  }

  @override
  bool shouldRepaint(_TornStripPainter old) => false;
}
