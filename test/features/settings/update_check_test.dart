import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/core/di/core_providers.dart';
import 'package:mero_focus/core/platform/app_info_channel.dart';
import 'package:mero_focus/core/theme/app_theme.dart';
import 'package:mero_focus/features/settings/domain/entities/app_update.dart';
import 'package:mero_focus/features/settings/domain/repositories/update_repository.dart';
import 'package:mero_focus/features/settings/presentation/pages/about_page.dart';
import 'package:mero_focus/features/settings/presentation/providers/app_info_provider.dart';
import 'package:mero_focus/features/settings/presentation/providers/update_providers.dart';
import 'package:mero_focus/features/settings/presentation/widgets/update_coordinator.dart';
import 'package:mero_focus/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _arm64Url = 'https://example.com/mero-focus-1.1.0-arm64-v8a.apk';
const _armv7Url = 'https://example.com/mero-focus-1.1.0-armeabi-v7a.apk';

const _update = AppUpdate(
  version: '1.1.0',
  build: 3,
  mandatory: false,
  minSupportedBuild: 1,
  notes: {
    'en': 'Redesigned tasks and subtasks.',
    'ar': 'إعادة تصميم المهام والمهام الفرعية.',
  },
  downloads: {'arm64-v8a': _arm64Url, 'armeabi-v7a': _armv7Url},
);

class _FakeUpdateRepository implements UpdateRepository {
  _FakeUpdateRepository({this.result = _update});

  AppUpdate result;
  int calls = 0;

  @override
  Future<AppUpdate> fetchLatest() async {
    calls++;
    return result;
  }
}

class _ThrowingUpdateRepository implements UpdateRepository {
  @override
  Future<AppUpdate> fetchLatest() async => throw Exception('offline');
}

const _externalChannel = MethodChannel('mero_focus/external_links');

void main() {
  final openedUrls = <String>[];
  var openResult = true;

  setUp(() {
    openedUrls.clear();
    openResult = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_externalChannel, (call) async {
          if (call.method == 'openUrl') {
            openedUrls.add(
              (call.arguments as Map<Object?, Object?>)['url']! as String,
            );
            return openResult;
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_externalChannel, null);
  });

  Future<void> pumpAbout(
    WidgetTester tester, {
    required UpdateRepository repository,
    AppInfo info = const AppInfo(
      version: '1.0.1',
      buildNumber: '2',
      supportedAbis: ['arm64-v8a'],
    ),
    Map<String, Object> prefs = const <String, Object>{},
  }) async {
    SharedPreferences.setMockInitialValues(prefs);
    final preferences = await SharedPreferences.getInstance();
    tester.view.physicalSize = const Size(900, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          appInfoProvider.overrideWith((ref) async => info),
          updateRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const AboutPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('manual check shows the dialog and Later dismisses the build', (
    tester,
  ) async {
    final repository = _FakeUpdateRepository();
    await pumpAbout(tester, repository: repository);

    expect(find.text('Check for updates'), findsOneWidget);
    expect(find.text('See if a newer version is available'), findsOneWidget);

    await tester.tap(find.text('Check for updates'));
    await tester.pumpAndSettle();

    expect(repository.calls, 1);
    expect(find.text('Update available'), findsOneWidget);
    expect(find.text("What's new"), findsOneWidget);
    expect(find.text('Redesigned tasks and subtasks.'), findsOneWidget);
    expect(
      find.text(
        'Version 1.1.0 is available. Updating keeps all your tasks, sessions and settings on this device.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Later'));
    await tester.pumpAndSettle();
    expect(find.text('Update available'), findsNothing);
    expect(find.text('Version 1.1.0 is available'), findsOneWidget);

    final context = tester.element(find.byType(AboutPage));
    final prefs = ProviderScope.containerOf(
      context,
    ).read(sharedPreferencesProvider);
    expect(prefs.getInt(UpdateController.dismissedBuildKey), 3);
  });

  testWidgets('up-to-date and failed manual checks stay inline', (
    tester,
  ) async {
    final repository = _FakeUpdateRepository(
      result: const AppUpdate(
        version: '1.0.1',
        build: 2,
        mandatory: false,
        minSupportedBuild: 0,
        notes: {},
        downloads: {'arm64-v8a': _arm64Url},
      ),
    );
    await pumpAbout(tester, repository: repository);

    await tester.tap(find.text('Check for updates'));
    await tester.pumpAndSettle();
    expect(find.text("You're up to date"), findsOneWidget);
    expect(find.text('Update available'), findsNothing);
  });

  testWidgets('a failed manual check shows the inline error', (tester) async {
    final repository = _ThrowingUpdateRepository();
    await pumpAbout(tester, repository: repository);

    await tester.tap(find.text('Check for updates'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        "Couldn't check for updates. Check your connection and try again.",
      ),
      findsOneWidget,
    );
    expect(find.text('Update available'), findsNothing);
  });

  testWidgets('mandatory update has no Later and opens the ABI download', (
    tester,
  ) async {
    const mandatory = AppUpdate(
      version: '1.2.0',
      build: 4,
      mandatory: true,
      minSupportedBuild: 1,
      notes: {'en': 'Important fix.'},
      downloads: {'arm64-v8a': _arm64Url, 'armeabi-v7a': _armv7Url},
    );
    final repository = _FakeUpdateRepository(result: mandatory);
    await pumpAbout(
      tester,
      repository: repository,
      info: const AppInfo(
        version: '1.0.1',
        buildNumber: '2',
        supportedAbis: ['armeabi-v7a', 'arm64-v8a'],
      ),
    );

    await tester.tap(find.text('Check for updates'));
    await tester.pumpAndSettle();

    expect(find.text('Update required'), findsOneWidget);
    expect(find.text('Later'), findsNothing);

    await tester.tap(find.text('Update now'));
    await tester.pumpAndSettle();
    expect(openedUrls, <String>[_armv7Url]);
    expect(find.text('Update required'), findsNothing);
  });

  testWidgets('a failed download open reports the error inside the dialog', (
    tester,
  ) async {
    openResult = false;
    final repository = _FakeUpdateRepository();
    await pumpAbout(tester, repository: repository);

    await tester.tap(find.text('Check for updates'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Update now'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        "Couldn't open the download. Check your connection and try again.",
      ),
      findsOneWidget,
    );
    expect(find.text('Update available'), findsOneWidget);
  });

  Future<void> pumpCoordinator(
    WidgetTester tester,
    _FakeUpdateRepository repository, {
    Map<String, Object> prefs = const <String, Object>{},
  }) async {
    SharedPreferences.setMockInitialValues(prefs);
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          appInfoProvider.overrideWith(
            (ref) async => const AppInfo(
              version: '1.0.1',
              buildNumber: '2',
              supportedAbis: ['arm64-v8a'],
            ),
          ),
          updateRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const UpdateCoordinator(child: Scaffold(body: Text('Home'))),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('startup check prompts for a newer build', (tester) async {
    final repository = _FakeUpdateRepository();
    await pumpCoordinator(tester, repository);

    expect(repository.calls, 1);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Update available'), findsOneWidget);
  });

  testWidgets('startup check skips builds the user postponed', (tester) async {
    final repository = _FakeUpdateRepository();
    await pumpCoordinator(
      tester,
      repository,
      prefs: const <String, Object>{UpdateController.dismissedBuildKey: 3},
    );

    expect(repository.calls, 1);
    expect(find.text('Update available'), findsNothing);
  });
}
