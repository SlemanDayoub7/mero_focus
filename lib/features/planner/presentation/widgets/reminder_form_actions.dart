import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_context.dart';

/// Cancel / save footer of the reminder editor.
class ReminderFormActions extends StatelessWidget {
  const ReminderFormActions({
    super.key,
    required this.saving,
    required this.valid,
    required this.onCancel,
    required this.onSave,
  });

  final bool saving;
  final bool valid;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        TextButton(
          onPressed: saving ? null : onCancel,
          child: Text(l10n.actionCancel),
        ),
        const Spacer(),
        FilledButton(
          onPressed: valid && !saving ? onSave : null,
          child: Text(saving ? l10n.statusSaving : l10n.actionSave),
        ),
      ],
    );
  }
}
