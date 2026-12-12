import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/core/widgets/collage/collage_art.dart';
import 'package:mero_focus/core/widgets/collage/collage_backdrop.dart';

void main() {
  test('every generated layer parses into paint operations', () {
    expect(kCollageLayers, hasLength(10));
    final painted = kCollageLayers.where((layer) => layer.ops.isNotEmpty);
    expect(painted, hasLength(9), reason: 'the charcoal field is a token');
    for (final layer in painted) {
      for (final op in layer.ops) {
        expect(op.color, isNot(0), reason: '${layer.id} uses an invisible colour');
        if (!op.isCircle) {
          expect(op.d, startsWith('M'), reason: layer.id);
        }
      }
    }
  });

  test('every collaged piece is anchored inside the viewport', () {
    for (final layer in kCollageLayers.where((layer) => layer.ops.isNotEmpty)) {
      expect(layer.at.dx, inInclusiveRange(0, 1), reason: layer.id);
      expect(layer.at.dy, inInclusiveRange(0, 1), reason: layer.id);
      expect(layer.anchor.dx, inInclusiveRange(0, kCollageWidth), reason: layer.id);
      expect(layer.anchor.dy, inInclusiveRange(0, kCollageHeight), reason: layer.id);
    }
    // Pieces meant for a screen edge scale with that edge, never with "cover",
    // otherwise a tall phone would crop them away.
    final edge = kCollageLayers.firstWhere((l) => l.id == '03_stripes_tr');
    expect(edge.fit, CollageFit.width);
    expect(edge.at.dx, 1);
    final squiggle = kCollageLayers.firstWhere((l) => l.id == '08_squiggle_right');
    expect(squiggle.fit, CollageFit.height);
    expect(squiggle.at.dx, 1);
  });

  testWidgets('backdrop paints the collage and settles', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CollageBackdrop(separation: 0.4, grain: false),
        ),
      ),
    );

    // Assembly: separated pieces settle into their resting position.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));

    expect(tester.takeException(), isNull);
    expect(find.byType(CustomPaint), findsWidgets);
  });

  testWidgets('reduced motion renders the artwork flat', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: CollageBackdrop(separation: 0.5, breathing: true, grain: false),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(tester.takeException(), isNull);
  });
}
