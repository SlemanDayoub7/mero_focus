import 'app.dart';
import 'bootstrap.dart';
import 'core/config/app_environment.dart';
import 'overlay_main.dart';

/// Backward-compatible default entry point used by plain `flutter run` and by
/// tooling that does not pass `-t`. It uses the dev environment; publishable
/// builds must target `lib/main_release.dart` with `--flavor prod`.
///
/// See the README for build instructions.
Future<void> main() => bootstrap(
      environment: AppEnvironment.dev,
      app: const MeroFocusApp(),
    );

/// `flutter_overlay_window` starts a second isolate by resolving this exact
/// name in the root entry library, so every entry point must expose it.
@pragma('vm:entry-point')
void overlayMain() => runOverlayApp();
