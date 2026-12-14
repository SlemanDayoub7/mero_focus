/// Snoozed copies live at or above this id, so a normal resync — which cancels
/// every reminder notification and re-creates the set — never drops a nudge the
/// user asked to be reminded about again.
const int kSnoozeIdBase = 900000000;

/// How long the notification's "remind me later" button waits.
const Duration kSnoozeDelay = Duration(minutes: 10);

/// Action id of that button, shared with the background handler.
const String kSnoozeActionId = 'snooze';

/// Action id of the "start now" button. Unlike snooze it opens the app, so the
/// regular tap handler starts the focus session.
const String kStartActionId = 'start';
