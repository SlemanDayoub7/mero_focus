import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/core/widgets/collage/paper_surface.dart';
import 'package:mero_focus/core/widgets/collage/path_data.dart';
import 'package:mero_focus/core/widgets/nav/paper_nav_bar.dart';
import 'package:mero_focus/core/widgets/nav/paper_nav_destination.dart';
import 'package:mero_focus/core/widgets/nav/paper_nav_icons.dart';

const List<PaperNavDestination> _destinations = <PaperNavDestination>[
  PaperNavDestination(mark: PaperNavMark.timer, label: 'Timer'),
  PaperNavDestination(mark: PaperNavMark.tasks, label: 'Tasks'),
  PaperNavDestination(mark: PaperNavMark.reports, label: 'Reports'),
  PaperNavDestination(mark: PaperNavMark.settings, label: 'Settings'),
];

Widget _shell({
  required int selected,
  ValueChanged<int>? onSelected,
  double inset = 0,
  bool reduced = false,
}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(
        padding: EdgeInsets.only(bottom: inset),
        disableAnimations: reduced,
      ),
      child: Scaffold(
        bottomNavigationBar: PaperNavBar(
          selectedIndex: selected,
          onSelected: onSelected ?? (_) {},
          destinations: _destinations,
        ),
      ),
    ),
  );
}

void main() {
  test('every mark is path data that fits its 24 x 24 box', () {
    expect(PaperNavMark.values, hasLength(5));

    for (final mark in PaperNavMark.values) {
      expect(mark.paths, isNotEmpty, reason: '$mark has no ink');

      var left = 24.0, top = 24.0, right = 0.0, bottom = 0.0;
      for (final data in mark.paths) {
        final bounds = parsePathData(data).getBounds();
        expect(bounds.isEmpty, isFalse, reason: '$mark paints nothing');
        left = bounds.left < left ? bounds.left : left;
        top = bounds.top < top ? bounds.top : top;
        right = bounds.right > right ? bounds.right : right;
        bottom = bounds.bottom > bottom ? bounds.bottom : bottom;
      }

      // Inside the box, and big enough to still read at 24 dp.
      expect(left, inInclusiveRange(-0.5, 24.5), reason: '$mark');
      expect(top, inInclusiveRange(-0.5, 24.5), reason: '$mark');
      expect(right, inInclusiveRange(-0.5, 24.5), reason: '$mark');
      expect(bottom, inInclusiveRange(-0.5, 24.5), reason: '$mark');
      expect(
        right - left,
        greaterThanOrEqualTo(15),
        reason: '$mark is too small',
      );
      expect(
        bottom - top,
        greaterThanOrEqualTo(14),
        reason: '$mark is too small',
      );
    }
  });

  test('the marks are the five tabs of the shell', () {
    expect(PaperNavMark.values, [
      PaperNavMark.timer,
      PaperNavMark.tasks,
      PaperNavMark.reminders,
      PaperNavMark.reports,
      PaperNavMark.settings,
    ]);
  });

  testWidgets('the strip covers the gesture inset', (tester) async {
    await tester.pumpWidget(_shell(selected: 0, inset: 34));

    // 72 of content plus whatever the system bar takes at the bottom, so the
    // torn edge always sits above the gesture area.
    expect(tester.getSize(find.byType(PaperNavBar)), const Size(800, 106));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the selected tab is announced and one patch is pressed', (
    tester,
  ) async {
    final taps = <int>[];
    await tester.pumpWidget(_shell(selected: 0, onSelected: taps.add));
    // Disposed at the end of the body: the framework's end-of-test check runs
    // before addTearDown callbacks, so a handle kept that long looks leaked.
    final handle = tester.ensureSemantics();

    expect(find.byType(PaperPatch), findsOneWidget);
    expect(
      tester.getCenter(find.byType(PaperPatch)).dx,
      inInclusiveRange(40, 160),
      reason: 'the first slot owns the patch',
    );

    expect(
      tester.getSemantics(find.bySemanticsLabel('Timer')),
      matchesSemantics(
        label: 'Timer',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Settings')),
      matchesSemantics(
        label: 'Settings',
        isButton: true,
        isSelected: false,
        hasSelectedState: true,
        hasTapAction: true,
      ),
    );

    await tester.tap(find.bySemanticsLabel('Reports'));
    expect(taps, <int>[2]);

    handle.dispose();
  });

  testWidgets('selecting another tab lays the patch down in that slot', (
    tester,
  ) async {
    await tester.pumpWidget(_shell(selected: 0, reduced: true));
    await tester.pump();

    await tester.pumpWidget(_shell(selected: 2, reduced: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(find.byType(PaperPatch), findsOneWidget);
    expect(
      tester.getCenter(find.byType(PaperPatch)).dx,
      inInclusiveRange(450, 550),
      reason: 'the third slot is 400..600 wide',
    );
  });
}
