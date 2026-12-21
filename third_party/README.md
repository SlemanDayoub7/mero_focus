# Vendored plugins

These two packages are copied from pub.dev so the app can own two small pieces
of native behaviour that the published APIs do not expose. Everything else is
upstream; the patches below are the only differences.

| Package | Upstream version |
| --- | --- |
| `flutter_overlay_window` | 1.0.2 |
| `flutter_foreground_task` | 10.0.0 |

They are pinned to the last releases compatible with the project's Flutter /
Dart baseline (see `pubspec.yaml`).

## `flutter_overlay_window`

`android/.../OverlayService.java`

- **No second notification.** The service no longer calls
  `startForeground()` in `onCreate()`. The floating timer is started while the
  app is visible and the process is already foregrounded by the timer service
  (`flutter_foreground_task`), so Android only shows the single live-timer
  notification instead of two.
- **Tap to return.** Added `openApp()` and an `openApp` method on the overlay
  channel, which launches the app's task with `REORDER_TO_FRONT` so tapping the
  floating chip brings Mero Focus back instead of doing nothing.

`lib/src/overlay_window.dart`

- Added `FlutterOverlayWindow.openApp()`, used only from the overlay isolate.

## `flutter_foreground_task`

`android/.../service/ForegroundService.kt`

- `startService` / `updateService` accept an optional `notificationData` string
  map and store it with the notification content. The running-timer layout uses
  it for the live time, task, status, round, finish time, phase accent and
  paused flag without parsing display text.
- `createNotification()` attaches a custom `RemoteViews` content view when the
  host app provides `res/layout/mero_timer_notification.xml` (looked up by
  resource name, so every other app keeps the stock layout). The compact card
  shows the live time as the hero, a phase/round line, a task or finish-time
  line and an icon-only pause/resume button wired to the notification-button
  broadcast, with the localized button label kept as the content description.
  Focus uses the salmon paper accent; breaks use the cream paper accent.
  Stock actions are only added when the custom view is absent.
- Layout direction follows the script of the copy (Arabic → RTL), while the time
  stays LTR.
- `createNotificationChannel()` now creates the channel even when it exists,
  and `updateNotification()` calls it whenever the channel name or description
  changed. Android keeps the user's own channel settings but replaces the
  labels, so switching the app language also renames the channel in the
  system's notification settings while a session is running.

The layout, drawables and fonts live in `android/app/src/main/res/` of the app,
not in this package, so the design stays with the rest of the identity.

## Updating

1. Copy the new upstream release over the package directory.
2. Re-apply the patches above (they are marked `Mero Focus patch`).
3. Run `flutter pub get`, `flutter analyze` and build the dev APK.
