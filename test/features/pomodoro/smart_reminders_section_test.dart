import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/core/theme/app_font.dart';
import 'package:mero_focus/core/theme/app_theme.dart';
import 'package:mero_focus/features/planner/domain/entities/reminder.dart';
import 'package:mero_focus/features/planner/presentation/widgets/smart_reminder_tile.dart';
import 'package:mero_focus/l10n/app_localizations.dart';

Future<void> _pumpSection(
  WidgetTester tester, {
  required SmartReminderSettings settings,
  required ValueChanged<SmartReminderSettings> onChanged,
  Locale locale = const Locale('en'),
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.darkFor(fontFamily: AppFonts.familyFor(locale)),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: SmartRemindersSection(
            settings: settings,
            saving: false,
            onChanged: onChanged,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows all smart reminders enabled by default', (tester) async {
    SmartReminderSettings? changed;
    await _pumpSection(
      tester,
      settings: SmartReminderSettings.defaults(),
      onChanged: (value) => changed = value,
    );

    expect(find.text('Smart reminders'), findsOneWidget);
    expect(find.text('Keep your streak going'), findsOneWidget);
    expect(find.text("Finish today's goal"), findsOneWidget);
    expect(find.text('Tasks due today'), findsOneWidget);
    expect(find.text('Goal deadline is close'), findsOneWidget);

    final switches = tester.widgetList<Switch>(find.byType(Switch)).toList();
    expect(switches, hasLength(4));
    expect(switches.every((item) => item.value), isTrue);

    await tester.tap(find.byType(Switch).first);
    await tester.pump();

    expect(changed, isNotNull);
    expect(changed!.rule(SmartReminderKind.streak).enabled, isFalse);
    expect(changed!.rule(SmartReminderKind.dailyGoal).enabled, isTrue);
    expect(changed!.rule(SmartReminderKind.dueTasks).enabled, isTrue);
    expect(changed!.rule(SmartReminderKind.goalDeadline).enabled, isTrue);
  });

  testWidgets('fits a narrow Arabic screen', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpSection(
      tester,
      settings: SmartReminderSettings.defaults(),
      onChanged: (_) {},
      locale: const Locale('ar'),
    );

    expect(find.text('تذكيرات ذكية'), findsOneWidget);
    expect(find.text('حافظ على استمراريتك'), findsOneWidget);
    expect(find.text('أكمل هدفك اليومي'), findsOneWidget);
    expect(find.text('مهام مستحقة اليوم'), findsOneWidget);
    expect(find.text('موعد هدفك يقترب'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
