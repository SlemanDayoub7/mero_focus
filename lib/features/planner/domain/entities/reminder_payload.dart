import 'dart:convert';

/// Everything a reminder notification needs after it has been shown.
///
/// A tap opens the app, where the reminder is looked up again. The "remind me
/// later" action, on the other hand, runs in a background isolate while the app
/// may be dead: it only has this payload, so the already localized texts are
/// carried along to re-post the same nudge without the app's UI.
class ReminderPayload {
  const ReminderPayload({
    required this.reminderId,
    this.title = '',
    this.body = '',
    this.channelName = '',
    this.channelDescription = '',
    this.snoozeAction = '',
    this.startAction = '',
  });

  /// The saved reminder's id. `0` is the app's smart reminder.
  final int reminderId;
  final String title;
  final String body;

  /// Kept so a snoozed notification can recreate its channel and its button
  /// from the background isolate, where no localization is available.
  final String channelName;
  final String channelDescription;
  final String snoozeAction;

  /// Label of the "start now" button, carried along for the same reason.
  final String startAction;

  /// Legacy payload of the smart reminder, still understood when read back.
  static const String smart = 'smart';

  String encode() => jsonEncode(<String, Object?>{
    'r': reminderId,
    't': title,
    'b': body,
    'n': channelName,
    'd': channelDescription,
    'a': snoozeAction,
    's': startAction,
  });

  /// Reads the current JSON form, plus the older `r:<id>` / `smart` strings so
  /// notifications scheduled by an earlier build still open the right thing.
  static ReminderPayload? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    if (raw == smart) return const ReminderPayload(reminderId: 0);
    if (raw.startsWith('r:')) {
      final id = int.tryParse(raw.substring(2));
      return id == null ? null : ReminderPayload(reminderId: id);
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        final id = decoded['r'];
        if (id is int) {
          return ReminderPayload(
            reminderId: id,
            title: _text(decoded['t']),
            body: _text(decoded['b']),
            channelName: _text(decoded['n']),
            channelDescription: _text(decoded['d']),
            snoozeAction: _text(decoded['a']),
            startAction: _text(decoded['s']),
          );
        }
      }
    } catch (_) {
      // Not our payload: treat the notification as a plain "open the app".
    }
    return null;
  }

  static String _text(Object? value) => value is String ? value : '';
}
