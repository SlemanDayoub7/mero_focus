import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/core/theme/app_font.dart';
import 'package:mero_focus/core/theme/app_theme.dart';
import 'package:mero_focus/features/reports/presentation/widgets/analysis/analysis_filter_bar.dart';
import 'package:mero_focus/l10n/app_localizations.dart';

Future<void> _pumpFilterBar(WidgetTester tester, Locale locale) async {
  tester.view.physicalSize = const Size(420, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.darkFor(fontFamily: AppFonts.familyFor(locale)),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: AnalysisFilterBar(
            rangeDays: 30,
            onRangeChanged: (_) {},
            label: null,
            labels: const <String>['Math', 'Physics'],
            onLabelChanged: (_) {},
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final locale in const <Locale>[Locale('en'), Locale('ar')]) {
    testWidgets('task dropdown follows the ${locale.languageCode} app font', (
      tester,
    ) async {
      await _pumpFilterBar(tester, locale);
      final family = AppFonts.familyFor(locale);

      final dropdown = tester.widget<DropdownButton<String?>>(
        find.byType(DropdownButton<String?>),
      );
      expect(dropdown.style?.fontFamily, family);

      // The selected item text (not the dropdown arrow icon) uses the family.
      final selected = find.descendant(
        of: find.byType(DropdownButton<String?>),
        matching: find.text('All tasks'),
      );
      expect(
        tester
            .widgetList<RichText>(
              find.descendant(of: selected, matching: find.byType(RichText)),
            )
            .every((text) => text.text.style?.fontFamily == family),
        isTrue,
      );

      // The opened menu items use it too, not the platform default.
      await tester.tap(find.byType(DropdownButton<String?>));
      await tester.pumpAndSettle();
      expect(find.text('Math'), findsOneWidget);
      final menuItem = tester.renderObject<RenderParagraph>(find.text('Math'));
      expect(menuItem.text.style?.fontFamily, family);
    });
  }
}
