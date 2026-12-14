import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_context.dart';

/// What the exit dialog decided. `null` (dismissed) and [stay] both keep the
/// app open.
enum ExitChoice { stay, keepRunning, exit }

/// Asks whether to keep the app open, move a live session to the background or
/// really exit.
Future<ExitChoice?> showExitConfirmationDialog(
  BuildContext context, {
  required bool live,
}) {
  final l10n = context.l10n;
  return showDialog<ExitChoice>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: Icon(live ? Icons.timer_outlined : Icons.exit_to_app),
      title: Text(l10n.exitConfirmTitle),
      content: Text(live ? l10n.exitConfirmBodyRunning : l10n.exitConfirmBodyIdle),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(ExitChoice.stay),
          child: Text(l10n.exitConfirmStay),
        ),
        if (live)
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(ExitChoice.keepRunning),
            child: Text(l10n.exitConfirmKeepRunning),
          )
        else
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(ExitChoice.exit),
            child: Text(l10n.exitConfirmExit),
          ),
      ],
    ),
  );
}
