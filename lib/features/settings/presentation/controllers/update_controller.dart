import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/core_providers.dart';
import '../../domain/entities/app_update.dart';
import '../providers/app_info_provider.dart';
import '../providers/update_repository_provider.dart';

/// Outcome of an update check, as seen by the UI.
class UpdateState {
  const UpdateState({
    this.latest,
    this.installedVersion,
    this.installedBuild,
    this.supportedAbis = const <String>[],
    this.checking = false,
    this.checked = false,
    this.failed = false,
  });

  /// Latest published release, if one was fetched successfully.
  final AppUpdate? latest;

  final String? installedVersion;
  final int? installedBuild;
  final List<String> supportedAbis;

  /// A check is in flight.
  final bool checking;

  /// At least one check completed in this session.
  final bool checked;

  /// The last manual check could not reach the manifest.
  final bool failed;

  /// Whether the published release is newer than the installed build.
  bool get hasUpdate =>
      latest != null &&
      installedBuild != null &&
      latest!.build > installedBuild!;

  /// Whether the available update must be applied before continuing.
  bool get isMandatory {
    if (!hasUpdate) return false;
    final update = latest!;
    return update.mandatory ||
        (update.minSupportedBuild > 0 &&
            installedBuild! < update.minSupportedBuild);
  }

  bool get upToDate => checked && !checking && !failed && !hasUpdate;
}

/// Checks the published manifest on launch/resume (throttled) and on demand.
class UpdateController extends Notifier<UpdateState> {
  static const String lastCheckKey = 'update_last_check_ms';
  static const String dismissedBuildKey = 'update_dismissed_build';
  static const String cachedReleaseKey = 'update_cached_release';
  static const Duration throttle = Duration(hours: 24);

  Future<bool>? _activeCheck;

  @override
  UpdateState build() => const UpdateState();

  /// Checks the manifest. Automatic checks run at most once per [throttle],
  /// reusing the cached release in between; [manual] checks always hit the
  /// network. Returns true when a release (fresh or cached) is available for
  /// the caller to offer, so callers can tell a skipped check from a result.
  Future<bool> check({bool manual = false}) {
    final active = _activeCheck;
    if (active != null) return active;
    final future = _performCheck(manual: manual);
    _activeCheck = future;
    unawaited(
      future.whenComplete(() {
        if (identical(_activeCheck, future)) _activeCheck = null;
      }),
    );
    return future;
  }

  Future<bool> _performCheck({required bool manual}) async {
    final preferences = ref.read(sharedPreferencesProvider);
    final now = DateTime.now().millisecondsSinceEpoch;
    final last = preferences.getInt(lastCheckKey);
    final throttled =
        !manual &&
        last != null &&
        now >= last &&
        now - last < throttle.inMilliseconds;

    final info =
        ref.read(appInfoProvider).value ??
        await ref.read(appInfoProvider.future);
    if (info == null) {
      if (manual) {
        state = UpdateState(
          latest: state.latest,
          installedVersion: state.installedVersion,
          installedBuild: state.installedBuild,
          supportedAbis: state.supportedAbis,
          checked: true,
          failed: true,
        );
      }
      return false;
    }

    final installedBuild = int.tryParse(info.buildNumber) ?? 0;

    if (throttled) {
      final cached = _decodeCached(preferences.getString(cachedReleaseKey));
      if (cached == null) return false;
      state = UpdateState(
        latest: cached,
        installedVersion: info.version,
        installedBuild: installedBuild,
        supportedAbis: info.supportedAbis,
        checked: true,
      );
      return true;
    }

    state = UpdateState(
      latest: state.latest,
      installedVersion: info.version,
      installedBuild: installedBuild,
      supportedAbis: info.supportedAbis,
      checking: true,
      checked: state.checked,
    );

    try {
      final latest = await ref.read(updateRepositoryProvider).fetchLatest();
      await preferences.setInt(
        lastCheckKey,
        DateTime.now().millisecondsSinceEpoch,
      );
      await preferences.setString(cachedReleaseKey, _encodeCached(latest));
      state = UpdateState(
        latest: latest,
        installedVersion: info.version,
        installedBuild: installedBuild,
        supportedAbis: info.supportedAbis,
        checked: true,
      );
      return true;
    } catch (_) {
      state = UpdateState(
        latest: state.latest,
        installedVersion: info.version,
        installedBuild: installedBuild,
        supportedAbis: info.supportedAbis,
        checked: manual ? true : state.checked,
        failed: manual,
      );
      return false;
    }
  }

  /// Whether the user already chose "Later" for this exact release.
  bool isDismissed(AppUpdate update) {
    final preferences = ref.read(sharedPreferencesProvider);
    return preferences.getInt(dismissedBuildKey) == update.build;
  }

  /// Remembers that this release should not be offered automatically again.
  Future<void> dismiss(AppUpdate update) async {
    await ref
        .read(sharedPreferencesProvider)
        .setInt(dismissedBuildKey, update.build);
  }

  static String _encodeCached(AppUpdate update) {
    return jsonEncode(<String, Object>{
      'version': update.version,
      'build': update.build,
      'mandatory': update.mandatory,
      'minSupportedBuild': update.minSupportedBuild,
      'notes': update.notes,
      'downloads': update.downloads,
    });
  }

  static AppUpdate? _decodeCached(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final version = decoded['version'];
      final build = decoded['build'];
      final mandatory = decoded['mandatory'];
      final minSupportedBuild = decoded['minSupportedBuild'];
      final rawNotes = decoded['notes'];
      final rawDownloads = decoded['downloads'];
      if (version is! String ||
          build is! int ||
          mandatory is! bool ||
          minSupportedBuild is! int ||
          rawNotes is! Map ||
          rawDownloads is! Map) {
        return null;
      }
      final notes = <String, String>{};
      for (final entry in rawNotes.entries) {
        if (entry.key is String && entry.value is String) {
          notes[entry.key as String] = entry.value as String;
        }
      }
      final downloads = <String, String>{};
      for (final entry in rawDownloads.entries) {
        if (entry.key is String && entry.value is String) {
          downloads[entry.key as String] = entry.value as String;
        }
      }
      if (downloads.isEmpty) return null;
      return AppUpdate(
        version: version,
        build: build,
        mandatory: mandatory,
        minSupportedBuild: minSupportedBuild,
        notes: Map.unmodifiable(notes),
        downloads: Map.unmodifiable(downloads),
      );
    } catch (_) {
      return null;
    }
  }
}
