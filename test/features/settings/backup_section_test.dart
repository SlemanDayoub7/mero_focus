import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/core/backup/backup_models.dart';
import 'package:mero_focus/core/backup/backup_providers.dart';
import 'package:mero_focus/core/config/app_environment.dart';
import 'package:mero_focus/core/database/app_database.dart';
import 'package:mero_focus/core/di/core_providers.dart';
import 'package:mero_focus/core/theme/app_theme.dart';
import 'package:mero_focus/features/background_overlay/presentation/controllers/background_session_controller.dart';
import 'package:mero_focus/features/focus/domain/entities/planner_preferences.dart';
import 'package:mero_focus/features/focus/presentation/providers/focus_providers.dart';
import 'package:mero_focus/features/settings/presentation/pages/settings_page.dart';
import 'package:mero_focus/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_backup_storage.dart';

const _infoChannel = MethodChannel('mero_focus/app_info');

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
      home: const SettingsPage(),
    );
  }
}

class _WidgetHarness {
  const _WidgetHarness({
    required this.db,
    required this.prefs,
    required this.storage,
  });

  final AppDatabase db;
  final SharedPreferences prefs;
  final FakeBackupStorage storage;
}

Future<_WidgetHarness> _pumpSettings(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  Size size = const Size(900, 2000),
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{
    'locale': locale.languageCode,
  });
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase.forTesting();
  final storage = FakeBackupStorage();
  addTearDown(db.close);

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
        appEnvironmentProvider.overrideWithValue(AppEnvironment.release),
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        backupStorageProvider.overrideWithValue(storage),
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
  return _WidgetHarness(db: db, prefs: prefs, storage: storage);
}

FilledButton _primaryButton(WidgetTester tester, String label) {
  return tester.widget<FilledButton>(
    find.ancestor(of: find.text(label), matching: find.byType(FilledButton)),
  );
}

void main() {
  testWidgets('shows backup folder and action state before setup', (
    tester,
  ) async {
    await _pumpSettings(tester);

    expect(find.text('Backup & restore'), findsOneWidget);
    expect(find.text('No folder selected'), findsOneWidget);
    expect(find.text('Tap to choose a folder'), findsOneWidget);
    expect(find.text('No backup saved yet'), findsOneWidget);
    expect(_primaryButton(tester, 'Back up now').onPressed, isNull);
    expect(
      find.ancestor(
        of: find.text('Restore backup'),
        matching: find.byType(OutlinedButton),
      ),
      findsOneWidget,
    );
  });

  testWidgets('choosing a folder enables and runs a manual backup', (
    tester,
  ) async {
    final h = await _pumpSettings(tester);
    h.storage.nextPickedFolder = const BackupFolder(
      uri: 'content://tree/backups',
      name: 'Mero Backups',
    );

    await tester.tap(find.text('No folder selected'));
    await tester.pumpAndSettle();

    expect(find.text('Mero Backups'), findsOneWidget);
    expect(find.text('Tap to change the folder'), findsOneWidget);
    expect(_primaryButton(tester, 'Back up now').onPressed, isNotNull);

    await tester.tap(find.text('Back up now'));
    await tester.pumpAndSettle();

    expect(find.text('Backup saved'), findsOneWidget);
    expect(find.textContaining('Last backup:'), findsOneWidget);
    final files = h.storage.folders['content://tree/backups']!;
    expect(files.keys.where((name) => name.contains('_manual_')), hasLength(1));
  });

  testWidgets('restore shows a preview, confirms and restores data', (
    tester,
  ) async {
    final h = await _pumpSettings(tester);
    await h.db.customStatement(
      'INSERT INTO tags (id, name, color_hex) VALUES (?, ?, ?)',
      <Object?>['tag-1', 'Original', '#FFFF9E8D'],
    );
    h.storage.nextPickedFolder = const BackupFolder(
      uri: 'content://tree/backups',
      name: 'Mero Backups',
    );
    await tester.tap(find.text('No folder selected'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Back up now'));
    await tester.pumpAndSettle();

    final folder = h.storage.folders['content://tree/backups']!;
    final manualName = folder.keys.firstWhere(
      (name) => name.contains('_manual_'),
    );
    final backupBytes = folder[manualName]!;

    await h.db.customStatement(
      'UPDATE tags SET name = ? WHERE id = ?',
      <Object?>['Mutated', 'tag-1'],
    );
    h.storage.nextPickedFile = PickedBackupFile(
      name: manualName,
      bytes: backupBytes,
    );

    await tester.tap(find.text('Restore backup'));
    await tester.pumpAndSettle();

    expect(find.text('Restore this backup?'), findsOneWidget);
    expect(find.text('Subjects & tags: 1'), findsOneWidget);
    expect(
      find.textContaining('A safety copy of your current data'),
      findsOneWidget,
    );

    await tester.tap(find.text('Restore'));
    await tester.pumpAndSettle();

    expect(find.text('Backup restored'), findsOneWidget);
    final row = await h.db.customSelect('SELECT name FROM tags').getSingle();
    expect(row.data['name'], 'Original');
    expect(
      folder.keys.where((name) => name.contains('_safety_')),
      hasLength(1),
    );
  });

  testWidgets('picking an invalid file shows an inline error', (tester) async {
    final h = await _pumpSettings(tester);
    h.storage.nextPickedFile = PickedBackupFile(
      name: 'broken.json.gz',
      bytes: Uint8List.fromList(utf8.encode('{not valid')),
    );

    await tester.tap(find.text('Restore backup'));
    await tester.pumpAndSettle();

    expect(
      find.text('This file is not a valid Mero Focus backup.'),
      findsOneWidget,
    );
    expect(find.text('Restore this backup?'), findsNothing);
  });

  testWidgets('Arabic narrow phone layout fits the backup section', (
    tester,
  ) async {
    const locale = Locale('ar');
    final l10n = lookupAppLocalizations(locale);
    await _pumpSettings(tester, locale: locale, size: const Size(360, 800));

    await tester.scrollUntilVisible(
      find.text(l10n.settingsBackupSection),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text(l10n.settingsBackupSection), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text(l10n.backupFolderNone),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text(l10n.backupFolderNone), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text(l10n.backupRestore),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.backupRestore), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
