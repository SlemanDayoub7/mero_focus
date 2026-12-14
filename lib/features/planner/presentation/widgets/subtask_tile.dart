import 'package:flutter/material.dart';

import '../../../../core/formatting/duration_labels.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../focus/domain/entities/subtask.dart';
import '../controllers/focus_totals.dart';

enum _SubtaskMenu { rename, delete }

/// One subtask row: name, its time and sessions, a play button and the
/// rename / delete menu.
class SubtaskTile extends StatelessWidget {
  const SubtaskTile({
    super.key,
    required this.subtask,
    required this.total,
    required this.onStart,
    required this.onRename,
    required this.onDelete,
  });

  final Subtask subtask;
  final FocusTotal total;
  final VoidCallback onStart;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.subdirectory_arrow_right),
      title: Text(subtask.name),
      subtitle: Text(
        '${total.time.label(l10n)}'
        ' • ${l10n.subjectSessionsDone(total.sessions)}',
      ),
      onTap: onStart,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton.filledTonal(
            tooltip: l10n.taskStartFocus,
            icon: const Icon(Icons.play_arrow),
            onPressed: onStart,
          ),
          PopupMenuButton<_SubtaskMenu>(
            tooltip: l10n.actionMore,
            onSelected: (value) => switch (value) {
              _SubtaskMenu.rename => onRename(),
              _SubtaskMenu.delete => onDelete(),
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _SubtaskMenu.rename,
                child: Text(l10n.subtaskRename),
              ),
              PopupMenuItem(
                value: _SubtaskMenu.delete,
                child: Text(l10n.actionDelete),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
