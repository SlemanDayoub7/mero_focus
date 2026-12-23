import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/features/settings/data/update_manifest_client.dart';

void main() {
  final baseUri = Uri.parse(
    'https://slemandayoub7.github.io/mero_focus_site/downloads/latest.json',
  );

  Map<String, Object?> manifest({
    Object? version = '1.1.0',
    Object? build = 3,
    Object? mandatory = false,
    Object? minSupportedBuild = 1,
    Object? notes = const {'en': 'New tasks', 'ar': 'مهام جديدة'},
    Object? downloads = const {
      'arm64-v8a': 'mero-focus-1.1.0-arm64-v8a.apk',
      'armeabi-v7a':
          'https://github.com/SlemanDayoub7/mero_focus/releases/download/v1.1.0/mero-focus-1.1.0-armeabi-v7a.apk',
    },
  }) {
    return {
      'version': version,
      'build': build,
      'mandatory': mandatory,
      'minSupportedBuild': minSupportedBuild,
      'notes': notes,
      'downloads': downloads,
    };
  }

  test('parses the manifest and resolves relative downloads', () {
    final update = UpdateManifestClient.parseAppUpdate(
      jsonEncode(manifest()),
      baseUri: baseUri,
    );

    expect(update.version, '1.1.0');
    expect(update.build, 3);
    expect(update.mandatory, isFalse);
    expect(update.minSupportedBuild, 1);
    expect(update.notesFor('en'), 'New tasks');
    expect(update.notesFor('ar'), 'مهام جديدة');
    expect(
      update.downloads['arm64-v8a'],
      'https://slemandayoub7.github.io/mero_focus_site/downloads/mero-focus-1.1.0-arm64-v8a.apk',
    );
    expect(
      update.downloads['armeabi-v7a'],
      'https://github.com/SlemanDayoub7/mero_focus/releases/download/v1.1.0/mero-focus-1.1.0-armeabi-v7a.apk',
    );
  });

  test('notes fall back to English and then any available language', () {
    final fallback = UpdateManifestClient.parseAppUpdate(
      jsonEncode(manifest(notes: {'en': 'English notes'})),
      baseUri: baseUri,
    );
    expect(fallback.notesFor('ar'), 'English notes');

    final other = UpdateManifestClient.parseAppUpdate(
      jsonEncode(manifest(notes: {'fr': 'Notes françaises'})),
      baseUri: baseUri,
    );
    expect(other.notesFor('ar'), 'Notes françaises');

    final empty = UpdateManifestClient.parseAppUpdate(
      jsonEncode(manifest(notes: <String, String>{})),
      baseUri: baseUri,
    );
    expect(empty.notesFor('en'), isNull);
  });

  test('picks the download matching the device ABI order', () {
    final update = UpdateManifestClient.parseAppUpdate(
      jsonEncode(manifest()),
      baseUri: baseUri,
    );

    expect(
      update.downloadForAbis(const ['armeabi-v7a', 'arm64-v8a']),
      endsWith('mero-focus-1.1.0-armeabi-v7a.apk'),
    );
    expect(
      update.downloadForAbis(const ['arm64-v8a']),
      endsWith('mero-focus-1.1.0-arm64-v8a.apk'),
    );
    // Unknown ABI falls back to arm64 before anything else.
    expect(
      update.downloadForAbis(const ['mips']),
      endsWith('mero-focus-1.1.0-arm64-v8a.apk'),
    );
  });

  test('rejects malformed manifests', () {
    expect(
      () => UpdateManifestClient.parseAppUpdate('[]', baseUri: baseUri),
      throwsFormatException,
    );
    expect(
      () => UpdateManifestClient.parseAppUpdate(
        jsonEncode(manifest(version: '')),
        baseUri: baseUri,
      ),
      throwsFormatException,
    );
    expect(
      () => UpdateManifestClient.parseAppUpdate(
        jsonEncode(manifest(build: '3')),
        baseUri: baseUri,
      ),
      throwsFormatException,
    );
    expect(
      () => UpdateManifestClient.parseAppUpdate(
        jsonEncode(manifest(downloads: <String, String>{})),
        baseUri: baseUri,
      ),
      throwsFormatException,
    );
    expect(
      () => UpdateManifestClient.parseAppUpdate(
        jsonEncode(
          manifest(downloads: const {'arm64-v8a': 'javascript:alert(1)'}),
        ),
        baseUri: baseUri,
      ),
      throwsFormatException,
    );
  });
}
