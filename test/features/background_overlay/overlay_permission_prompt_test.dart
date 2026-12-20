import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/core/di/core_providers.dart';
import 'package:mero_focus/features/background_overlay/domain/entities/overlay_timer_data.dart';
import 'package:mero_focus/features/background_overlay/domain/repositories/background_services.dart';
import 'package:mero_focus/features/background_overlay/presentation/controllers/background_session_controller.dart';
import 'package:mero_focus/features/background_overlay/presentation/widgets/background_session_coordinator.dart';
import 'package:mero_focus/features/focus/domain/entities/planner_preferences.dart';
import 'package:mero_focus/features/focus/presentation/providers/focus_providers.dart';
import 'package:mero_focus/features/timer/data/services/no_op_white_noise.dart';
import 'package:mero_focus/features/timer/data/services/timer_ticker.dart';
import 'package:mero_focus/features/timer/presentation/controllers/pomodoro_timer_controller.dart';
import 'package:mero_focus/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _promptTitle = 'Enable floating timer?';

Future<
  ({
    ProviderContainer container,
    _FakeFloatingOverlay overlay,
    SharedPreferences prefs,
  })
>
_pumpCoordinator(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final prefs = await SharedPreferences.getInstance();
  final overlay = _FakeFloatingOverlay();
  final foreground = _FakeForegroundTimerService();
  final ticker = _FakeTimerTicker();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        plannerPreferencesProvider.overrideWithValue(
          const AsyncData(PlannerPreferences()),
        ),
        timerTickerProvider.overrideWithValue(ticker),
        whiteNoisePortProvider.overrideWithValue(const NoOpWhiteNoise()),
        foregroundTimerServiceProvider.overrideWithValue(foreground),
        floatingOverlayServiceProvider.overrideWithValue(overlay),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('en'),
        home: BackgroundSessionCoordinator(child: SizedBox.shrink()),
      ),
    ),
  );
  await tester.pumpAndSettle();

  final container = ProviderScope.containerOf(
    tester.element(find.byType(BackgroundSessionCoordinator)),
    listen: false,
  );
  return (container: container, overlay: overlay, prefs: prefs);
}

void main() {
  testWidgets('opening the app never asks for overlay permission', (
    tester,
  ) async {
    final context = await _pumpCoordinator(tester);

    expect(find.text(_promptTitle), findsNothing);
    expect(context.overlay.permissionRequests, 0);
    expect(context.prefs.getBool('overlay_permission_prompted'), isNull);
  });

  testWidgets('the first Start asks once; later starts stay quiet', (
    tester,
  ) async {
    final context = await _pumpCoordinator(tester);
    final timer = context.container.read(pomodoroTimerProvider.notifier);

    timer.start();
    await tester.pumpAndSettle();
    expect(find.text(_promptTitle), findsOneWidget);
    expect(context.overlay.permissionRequests, 0);

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.text(_promptTitle), findsNothing);
    expect(context.prefs.getBool('overlay_permission_prompted'), isTrue);

    timer.pause();
    await tester.pumpAndSettle();
    timer.start();
    await tester.pumpAndSettle();
    expect(find.text(_promptTitle), findsNothing);
    expect(context.overlay.permissionRequests, 0);
  });

  testWidgets('confirming opens the overlay permission request', (
    tester,
  ) async {
    final context = await _pumpCoordinator(tester);

    context.container.read(pomodoroTimerProvider.notifier).start();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();

    expect(context.overlay.permissionRequests, 1);
    expect(context.prefs.getBool('overlay_permission_prompted'), isTrue);
    expect(find.text(_promptTitle), findsNothing);
  });
}

class _FakeFloatingOverlay implements FloatingOverlayService {
  int permissionRequests = 0;
  bool _granted = false;

  @override
  Future<bool> isPermissionGranted() async => _granted;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    _granted = true;
    return true;
  }

  @override
  Future<bool> show({
    required String notificationTitle,
    required String notificationText,
    required OverlayTimerData data,
  }) async => true;

  @override
  Future<bool> update(OverlayTimerData data) async => true;

  @override
  Future<bool> close() async => true;

  @override
  Future<bool> get isActive async => false;
}

class _FakeForegroundTimerService implements ForegroundTimerService {
  @override
  Future<bool> get isRunning async => false;

  @override
  Future<bool> initialize({
    String? channelName,
    String? channelDescription,
  }) async => true;

  @override
  Future<bool> start({
    required String notificationTitle,
    required String notificationText,
    required Map<String, String> notificationData,
    String? toggleActionLabel,
    String? stopActionLabel,
  }) async => true;

  @override
  Future<bool> update({
    required String notificationTitle,
    required String notificationText,
    required Map<String, String> notificationData,
    String? toggleActionLabel,
    String? stopActionLabel,
  }) async => true;

  @override
  Future<bool> stop() async => true;
}

class _FakeTimerTicker implements TimerTicker {
  bool _running = false;

  @override
  bool get isRunning => _running;

  @override
  void start(void Function() onTick) => _running = true;

  @override
  void stop() => _running = false;
}
