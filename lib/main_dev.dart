import 'app.dart';
import 'bootstrap.dart';
import 'core/config/app_environment.dart';
import 'overlay_main.dart';

/// Development entry point.
///
/// Build/run with:
/// `flutter run --flavor dev -t lib/main_dev.dart`
Future<void> main() => bootstrap(
      environment: AppEnvironment.dev,
      app: const MeroFocusApp(),
    );

/// Floating-timer isolate: must live in the root entry library (see
/// `overlay_main.dart`).
@pragma('vm:entry-point')
void overlayMain() => runOverlayApp();
