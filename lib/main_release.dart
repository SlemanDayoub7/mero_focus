import 'app.dart';
import 'bootstrap.dart';
import 'core/config/app_environment.dart';
import 'overlay_main.dart';

/// Publishable entry point.
///
/// Build with:
/// `flutter build appbundle --flavor prod -t lib/main_release.dart`
Future<void> main() => bootstrap(
      environment: AppEnvironment.release,
      app: const MeroFocusApp(),
    );

/// Floating-timer isolate: must live in the root entry library (see
/// `overlay_main.dart`).
@pragma('vm:entry-point')
void overlayMain() => runOverlayApp();
