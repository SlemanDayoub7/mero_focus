import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/core/widgets/app_app_bar.dart';
import 'package:mero_focus/core/widgets/collage/collage_marks.dart';

Widget _screen(String title) {
  return MaterialApp(
    home: Scaffold(appBar: AppAppBar(title: title)),
  );
}

void main() {
  testWidgets('the underline is exactly as long as the title it signs',
      (tester) async {
    for (final title in <String>['Timer', 'Reports', 'Focus session']) {
      await tester.pumpWidget(_screen(title));
      await tester.pump();

      final text = tester.getSize(find.text(title));
      final mark = tester.getSize(find.byType(SquiggleUnderline));

      expect(
        mark.width,
        moreOrLessEquals(text.width, epsilon: 0.5),
        reason: '"$title" should be underlined edge to edge',
      );
      // The mark keeps its own height; only the length follows the text.
      expect(mark.height, 4);
    }
  });

  testWidgets('a long title keeps the underline on one line', (tester) async {
    const title = 'A rather long session name that fills the bar';
    await tester.pumpWidget(_screen(title));

    final text = tester.getSize(find.text(title));
    final mark = tester.getSize(find.byType(SquiggleUnderline));

    expect(text.height, lessThan(40), reason: 'title must not wrap');
    expect(mark.width, moreOrLessEquals(text.width, epsilon: 0.5));
    expect(tester.takeException(), isNull);
  });
}
