import 'package:flutter/services.dart';

/// Version and build number of the installed app.
class AppInfo {
  const AppInfo({
    required this.version,
    required this.buildNumber,
    this.supportedAbis = const <String>[],
  });

  final String version;
  final String buildNumber;

  /// Android ABI names in the platform's preference order, e.g.
  /// `['arm64-v8a', 'armeabi-v7a']`. Empty when the host does not provide it.
  final List<String> supportedAbis;
}

/// Reads the app metadata from the Android package manager.
///
/// The host already owns a small MethodChannel for lifecycle calls; app
/// metadata is the second thing Flutter cannot obtain on its own, and keeping
/// it native avoids a plugin whose Kotlin incremental cache fails when the
/// Pub cache and the project live on different Windows drives.
class AppInfoChannel {
  const AppInfoChannel();

  static const MethodChannel _channel = MethodChannel('mero_focus/app_info');

  /// Returns null when the host does not expose the channel (tests or a
  /// non-Android platform), so the About card can stay neutral instead of
  /// failing.
  Future<AppInfo?> load() async {
    try {
      final data = await _channel.invokeMapMethod<String, Object?>(
        'getAppInfo',
      );
      final version = data?['version'];
      final build = data?['build'];
      if (version is! String || build is! String) return null;
      final rawAbis = data?['abis'];
      final abis = rawAbis is List
          ? rawAbis.whereType<String>().toList(growable: false)
          : const <String>[];
      return AppInfo(version: version, buildNumber: build, supportedAbis: abis);
    } catch (_) {
      return null;
    }
  }
}
