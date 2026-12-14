import 'package:flutter/material.dart';

import '../../../../core/formatting/duration_labels.dart';
import '../../../../core/l10n/l10n_context.dart';

/// The "general" row of a fixed task: focus time that is not attached to any
/// subtask, plus the play button that starts a session on the task itself.
class SubjectGeneralTile extends StatelessWidget {
  const SubjectGeneralTile({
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
      trailing: IconButton.filledTonal(
        tooltip: l10n.taskStartFocus,
        icon: const Icon(Icons.play_arrow),
        onPressed: onStart,
      ),
      onTap: onStart,
    );
  }
}
