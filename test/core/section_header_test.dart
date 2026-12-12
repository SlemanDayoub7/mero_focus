import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/core/widgets/collage/collage_marks.dart';
import 'package:mero_focus/core/widgets/section_header.dart';

Widget _screen(Widget header) {
  return MaterialApp(
    home: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: header),
    ),
  );
}

void main() {
  testWidgets('the section underline is as long as its title', (tester) async {
    await tester.pumpWidget(_screen(const SectionHeader(title: 'Today')));

    final text = tester.getSize(find.text('Today'));
    final mark = tester.getSize(find.byType(SquiggleUnderline));

    expect(mark.width, moreOrLessEquals(text.width, epsilon: 0.5));
    expect(mark.height, 4);
  });

  testWidgets('the underline follows the title, not the count pill',
      (tester) async {
    await tester.pumpWidget(
      _screen(const SectionHeader(title: 'Completed', count: 12)),
    );

    final text = tester.getSize(find.text('Completed'));
    final mark = tester.getSize(find.byType(SquiggleUnderline));

    expect(mark.width, moreOrLessEquals(text.width, epsilon: 0.5));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a truncated title is underlined exactly as wide as it shows',
      (tester) async {
    await tester.pumpWidget(
      _screen(
        const SizedBox(
          width: 120,
          child: SectionHeader(title: 'A very long section title indeed'),
        ),
      ),
    );

    final text = tester.getSize(find.text('A very long section title indeed'));
    final mark = tester.getSize(find.byType(SquiggleUnderline));

    // The row clamps the title to its slot; the rule must not outrun it.
    expect(mark.width, moreOrLessEquals(text.width, epsilon: 0.5));
    expect(mark.width, lessThanOrEqualTo(120));
    expect(tester.takeException(), isNull);
  });
}
