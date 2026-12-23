import 'package:flutter/material.dart';

import '../../../../core/formatting/duration_labels.dart';
import '../../../../core/l10n/l10n_context.dart';
import 'focus_start_button.dart';

/// The "general" row of a fixed task: focus time that is not attached to any
/// subtask, plus the play button that starts a session on the task itself.
class SubtaskGeneralTile extends StatelessWidget {
  const SubtaskGeneralTile({
    super.key,
    required this.elapsed,
    required this.onStart,
  });

  final Duration elapsed;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.layers_outlined),
      title: Text(l10n.subtaskGeneral),
      subtitle: Text(elapsed.label(l10n)),
      trailing: FocusStartButton(
        tooltip: l10n.taskStartFocus,
        onPressed: onStart,
      ),
      onTap: onStart,
    );
  }
}
