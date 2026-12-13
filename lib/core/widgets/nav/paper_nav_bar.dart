import 'package:flutter/material.dart';

import 'paper_nav_destination.dart';
import 'paper_nav_destination_tile.dart';
import 'torn_strip_painter.dart';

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
            child: CustomPaint(painter: TornStripPainter()),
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
                    child: PaperNavDestinationTile(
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
