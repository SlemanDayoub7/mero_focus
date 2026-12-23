import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/core/di/core_providers.dart';
import 'package:mero_focus/core/platform/app_info_channel.dart';
import 'package:mero_focus/features/settings/domain/entities/app_update.dart';
import 'package:mero_focus/features/settings/domain/repositories/update_repository.dart';
import 'package:mero_focus/features/settings/presentation/providers/app_info_provider.dart';
import 'package:mero_focus/features/settings/presentation/providers/update_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _update = AppUpdate(
  version: '1.1.0',
  build: 3,
  mandatory: false,
  minSupportedBuild: 1,
  notes: {'en': 'New tasks', 'ar': 'مهام جديدة'},
  downloads: {
    'arm64-v8a': 'https://example.com/mero-focus-1.1.0-arm64-v8a.apk',
  },
);

class _FakeUpdateRepository implements UpdateRepository {
  _FakeUpdateRepository({this.result = _update, this.error});

  AppUpdate result;
  Object? error;
  int calls = 0;

  @override
  Future<AppUpdate> fetchLatest() async {
    calls++;
    if (error != null) throw error!;
    return result;
  }
}

Future<ProviderContainer> _container({
  required _FakeUpdateRepository repository,
  AppInfo info = const AppInfo(
    version: '1.0.1',
    buildNumber: '2',
    supportedAbis: ['arm64-v8a'],
  ),
  Map<String, Object> initialPrefs = const <String, Object>{},
}) async {
  SharedPreferences.setMockInitialValues(initialPrefs);
  final preferences = await SharedPreferences.getInstance();
  return ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(preferences),
      appInfoProvider.overrideWith((ref) async => info),
      updateRepositoryProvider.overrideWithValue(repository),
    ],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a newer build is reported as an available update', () async {
    final repository = _FakeUpdateRepository();
    final container = await _container(repository: repository);
    addTearDown(container.dispose);

    final fetched = await container
        .read(updateControllerProvider.notifier)
        .check(manual: true);
    final state = container.read(updateControllerProvider);

    expect(fetched, isTrue);
    expect(repository.calls, 1);
    expect(state.hasUpdate, isTrue);
    expect(state.isMandatory, isFalse);
    expect(state.checked, isTrue);
    expect(state.failed, isFalse);
    expect(state.installedBuild, 2);
    expect(state.latest!.version, '1.1.0');
    expect(state.supportedAbis, <String>['arm64-v8a']);
  });

  test('same or older build is up to date', () async {
    final repository = _FakeUpdateRepository(result: _update);
    final container = await _container(
      repository: repository,
      info: const AppInfo(version: '1.1.0', buildNumber: '3'),
    );
    addTearDown(container.dispose);

    await container.read(updateControllerProvider.notifier).check(manual: true);
    final state = container.read(updateControllerProvider);

    expect(state.hasUpdate, isFalse);
    expect(state.upToDate, isTrue);
  });

  test('automatic checks are throttled but manual checks always run', () async {
    final repository = _FakeUpdateRepository();
    final now = DateTime.now().millisecondsSinceEpoch;
    final container = await _container(
      repository: repository,
      initialPrefs: <String, Object>{UpdateController.lastCheckKey: now},
    );
    addTearDown(container.dispose);

    final controller = container.read(updateControllerProvider.notifier);
    expect(await controller.check(), isFalse);
    expect(repository.calls, 0);
    expect(container.read(updateControllerProvider).checked, isFalse);

    expect(await controller.check(manual: true), isTrue);
    expect(repository.calls, 1);
    expect(container.read(updateControllerProvider).checked, isTrue);
  });

  test('throttled automatic checks reuse the cached release', () async {
    final repository = _FakeUpdateRepository();
    final now = DateTime.now().millisecondsSinceEpoch;
    final container = await _container(
      repository: repository,
      initialPrefs: <String, Object>{
        UpdateController.lastCheckKey: now,
        UpdateController.cachedReleaseKey: jsonEncode(const <String, Object>{
          'version': '1.1.0',
          'build': 3,
          'mandatory': true,
          'minSupportedBuild': 1,
          'notes': {'en': 'New tasks'},
          'downloads': {
            'arm64-v8a': 'https://example.com/mero-focus-1.1.0-arm64-v8a.apk',
          },
        }),
      },
    );
    addTearDown(container.dispose);

    final controller = container.read(updateControllerProvider.notifier);
    expect(await controller.check(), isTrue);
    expect(repository.calls, 0);
    final state = container.read(updateControllerProvider);
    expect(state.hasUpdate, isTrue);
    expect(state.isMandatory, isTrue);
    expect(state.latest!.version, '1.1.0');
    expect(state.checked, isTrue);
  });

  test(
    'a successful fetch records the check time and caches the release',
    () async {
      final repository = _FakeUpdateRepository();
      final container = await _container(repository: repository);
      addTearDown(container.dispose);
      final prefs = container.read(sharedPreferencesProvider);

      await container.read(updateControllerProvider.notifier).check();

      expect(repository.calls, 1);
      expect(prefs.getInt(UpdateController.lastCheckKey), isNotNull);
      expect(prefs.getString(UpdateController.cachedReleaseKey), isNotNull);
    },
  );

  test(
    'manual failures are reported while automatic ones stay quiet',
    () async {
      final repository = _FakeUpdateRepository(error: Exception('offline'));
      final container = await _container(repository: repository);
      addTearDown(container.dispose);

      final controller = container.read(updateControllerProvider.notifier);
      expect(await controller.check(), isFalse);
      expect(container.read(updateControllerProvider).failed, isFalse);

      expect(await controller.check(manual: true), isFalse);
      final state = container.read(updateControllerProvider);
      expect(state.failed, isTrue);
      expect(state.checked, isTrue);
      expect(state.hasUpdate, isFalse);
      expect(state.upToDate, isFalse);
    },
  );

  test('mandatory updates come from the flag or the minimum build', () async {
    const forced = AppUpdate(
      version: '1.1.0',
      build: 3,
      mandatory: true,
      minSupportedBuild: 0,
      notes: {},
      downloads: {'arm64-v8a': 'https://example.com/app.apk'},
    );
    final forcedContainer = await _container(
      repository: _FakeUpdateRepository(result: forced),
    );
    addTearDown(forcedContainer.dispose);
    await forcedContainer
        .read(updateControllerProvider.notifier)
        .check(manual: true);
    expect(forcedContainer.read(updateControllerProvider).isMandatory, isTrue);

    const floor = AppUpdate(
      version: '1.1.0',
      build: 3,
      mandatory: false,
      minSupportedBuild: 3,
      notes: {},
      downloads: {'arm64-v8a': 'https://example.com/app.apk'},
    );
    final floorContainer = await _container(
      repository: _FakeUpdateRepository(result: floor),
    );
    addTearDown(floorContainer.dispose);
    await floorContainer
        .read(updateControllerProvider.notifier)
        .check(manual: true);
    expect(floorContainer.read(updateControllerProvider).isMandatory, isTrue);

    final allowedContainer = await _container(
      repository: _FakeUpdateRepository(result: floor),
      info: const AppInfo(version: '1.1.0', buildNumber: '3'),
    );
    addTearDown(allowedContainer.dispose);
    await allowedContainer
        .read(updateControllerProvider.notifier)
        .check(manual: true);
    expect(
      allowedContainer.read(updateControllerProvider).isMandatory,
      isFalse,
    );
  });

  test('dismissing remembers the release build', () async {
    final repository = _FakeUpdateRepository();
    final container = await _container(repository: repository);
    addTearDown(container.dispose);
    final controller = container.read(updateControllerProvider.notifier);

    expect(controller.isDismissed(_update), isFalse);
    await controller.dismiss(_update);
    expect(controller.isDismissed(_update), isTrue);
    expect(
      container
          .read(sharedPreferencesProvider)
          .getInt(UpdateController.dismissedBuildKey),
      3,
    );
  });
}
