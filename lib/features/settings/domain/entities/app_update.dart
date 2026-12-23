/// A newer app release advertised by the website's update manifest.
class AppUpdate {
  const AppUpdate({
    required this.version,
    required this.build,
    required this.mandatory,
    required this.minSupportedBuild,
    required this.notes,
    required this.downloads,
  });

  /// Human-readable version name, e.g. `1.1.0`.
  final String version;

  /// Monotonic Android version code. Updates are detected by comparing this
  /// with the installed build number.
  final int build;

  /// Whether every older installed build must update.
  final bool mandatory;

  /// Installed builds below this number must update. Zero disables the floor.
  final int minSupportedBuild;

  /// Release notes keyed by language code (`en`, `ar`).
  final Map<String, String> notes;

  /// Absolute APK URLs keyed by Android ABI (`arm64-v8a`, `armeabi-v7a`,
  /// `x86_64`).
  final Map<String, String> downloads;

  /// Notes for [languageCode], falling back to English and then to any
  /// non-empty entry.
  String? notesFor(String languageCode) {
    final localized = notes[languageCode]?.trim();
    if (localized != null && localized.isNotEmpty) return localized;
    final english = notes['en']?.trim();
    if (english != null && english.isNotEmpty) return english;
    for (final value in notes.values) {
      final trimmed = value.trim();
      if (trimmed.isNotEmpty) return trimmed;
    }
    return null;
  }

  /// The best download for a device listing [supportedAbis] in preference
  /// order. Falls back to arm64, then any available download.
  String? downloadForAbis(List<String> supportedAbis) {
    for (final abi in supportedAbis) {
      final url = downloads[abi];
      if (url != null && url.isNotEmpty) return url;
    }
    for (final preferred in const ['arm64-v8a', 'armeabi-v7a', 'x86_64']) {
      final url = downloads[preferred];
      if (url != null && url.isNotEmpty) return url;
    }
    for (final url in downloads.values) {
      if (url.isNotEmpty) return url;
    }
    return null;
  }
}
