import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/core/config/app_environment.dart';
import 'package:mero_focus/core/database/app_database.dart';
import 'package:mero_focus/core/demo/demo_data_seeder.dart';
import 'package:mero_focus/core/di/core_providers.dart';
import 'package:mero_focus/core/routing/app_router.dart';
import 'package:mero_focus/core/theme/app_theme.dart';
import 'package:mero_focus/features/background_overlay/presentation/controllers/background_session_controller.dart';
import 'package:mero_focus/features/focus/domain/entities/planner_preferences.dart';
import 'package:mero_focus/features/focus/presentation/providers/focus_providers.dart';
import 'package:mero_focus/features/settings/presentation/pages/about_page.dart';
import 'package:mero_focus/features/settings/presentation/pages/settings_page.dart';
import 'package:mero_focus/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _infoChannel = MethodChannel('mero_focus/app_info');
const _developerName = 'Sleman Dayoub · سليمان ديوب';

/// Mirrors the real app root: the locale comes from [localeProvider], so the
/// language toggle actually rebuilds the tree when it changes.
class _TestApp extends ConsumerWidget {
  const _TestApp();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    return MaterialApp(
      theme: AppTheme.dark,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      routes: <String, WidgetBuilder>{
        AppRouter.about: (_) => const AboutPage(),
      },
      home: const SettingsPage(),
    );
  }
}

Future<void> _pumpSettings(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  Size size = const Size(900, 1800),
  AppEnvironment environment = AppEnvironment.release,
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{
    'locale': locale.languageCode,
  });
  final prefs = await SharedPreferences.getInstance();
  final database = AppDatabase.forTesting();
  addTearDown(database.close);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(_infoChannel, (call) async {
    if (call.method == 'getAppInfo') {
      return <String, String>{'version': '1.0.0', 'build': '1'};
    }
    return null;
  });
  addTearDown(() => messenger.setMockMethodCallHandler(_infoChannel, null));

  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appEnvironmentProvider.overrideWithValue(environment),
        demoDataSeederProvider.overrideWithValue(
          DemoDataSeeder(database: database, preferences: prefs),
        ),
        sharedPreferencesProvider.overrideWithValue(prefs),
        plannerPreferencesProvider.overrideWithValue(
          const AsyncData(PlannerPreferences()),
        ),
        overlayPermissionGrantedProvider.overrideWith((ref) async => true),
        batteryExemptionGrantedProvider.overrideWith((ref) async => false),
      ],
      child: const _TestApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('About is the first section and opens the About page', (
    tester,
  ) async {
    await _pumpSettings(tester);

    expect(
      find.image(const AssetImage('assets/images/app_icon.png')),
      findsOneWidget,
    );
    expect(find.text(_developerName), findsOneWidget);

    final aboutTop = tester.getTopLeft(find.text('Mero Focus')).dy;
    final preferencesTop = tester.getTopLeft(find.text('Preferences')).dy;
    final languageTop = tester.getTopLeft(find.text('Language')).dy;
    final backgroundTop = tester
        .getTopLeft(find.text('Background & overlay'))
        .dy;
    expect(aboutTop, lessThan(preferencesTop));
    expect(preferencesTop, lessThan(languageTop));
    expect(languageTop, lessThan(backgroundTop));

    await tester.tap(find.text('Mero Focus'));
    await tester.pumpAndSettle();
    expect(find.byType(AboutPage), findsOneWidget);
  });

  testWidgets('permission cards use quiet actions and inline status', (
    tester,
  ) async {
    await _pumpSettings(tester);

    expect(find.text('Floating timer'), findsOneWidget);
    expect(find.text('Battery optimization'), findsOneWidget);
    expect(find.text('Enabled'), findsOneWidget);
    expect(find.text('Not enabled'), findsOneWidget);

    expect(
      find.widgetWithText(OutlinedButton, 'Exempt from optimization'),
      findsOneWidget,
    );
    expect(find.text('Grant overlay permission'), findsNothing);
  });

  testWidgets('language toggle switches locale and sound opens chooser', (
    tester,
  ) async {
    await _pumpSettings(tester);

    expect(find.text('Language'), findsOneWidget);
    expect(find.text('العربية'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);

    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(find.text('اللغة'), findsOneWidget);
    // Native labels stay readable and in the same order in Arabic.
    expect(find.text('العربية'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);

    await tester.tap(find.text('الصوت'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'بدون صوت'), findsOneWidget);
  });

  testWidgets('Arabic layout fits a narrow phone without overflow', (
    tester,
  ) async {
    await _pumpSettings(
      tester,
      locale: const Locale('ar'),
      size: const Size(360, 800),
    );

    expect(find.text('التفضيلات'), findsOneWidget);
    expect(find.text('اللغة'), findsOneWidget);
    expect(find.text('الصوت'), findsOneWidget);
    expect(find.text(_developerName), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('الخلفية والنافذة العائمة'), findsOneWidget);
  });

  testWidgets('demo data action is hidden in release builds', (
    tester,
  ) async {
    await _pumpSettings(tester);

    expect(find.text('Generate sample data'), findsNothing);
  });

  testWidgets('demo data action is available in dev builds', (tester) async {
    await _pumpSettings(tester, environment: AppEnvironment.dev);

    expect(find.text('Generate sample data'), findsOneWidget);
    expect(find.text('Fills every section with sample content'), findsOneWidget);
  });
}
