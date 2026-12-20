import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_context.dart';

/// Explains the floating timer before sending the user to Android's
/// "draw over other apps" settings, so the system screen never appears
/// without context.
Future<bool> showOverlayPermissionPrompt(BuildContext context) async {
  final l10n = context.l10n;
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: const Icon(Icons.picture_in_picture_alt_outlined),
      title: Text(l10n.overlayPermissionPromptTitle),
      content: Text(l10n.overlayPermissionPromptBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.overlayPermissionPromptLater),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.overlayPermissionPromptOpenSettings),
        ),
      ],
    ),
  );
  return result ?? false;
}
