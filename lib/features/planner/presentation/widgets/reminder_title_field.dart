import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_typography.dart';

/// Multi-line title field of the reminder editor.
class ReminderTitleField extends StatelessWidget {
  const ReminderTitleField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TextField(
      controller: controller,
      maxLines: 2,
      minLines: 1,
      style: AppTypography.body,
      textInputAction: TextInputAction.done,
      decoration: InputDecoration(
        labelText: l10n.reminderTitleLabel,
        hintText: l10n.reminderTitleHint,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
