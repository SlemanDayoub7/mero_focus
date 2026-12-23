import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_context.dart';

/// Dialog that asks for a new subtask name.
///
/// The text controller is owned by the dialog state so it is disposed with
/// the route, never while the closing animation still has the field mounted.
class RenameSubtaskDialog extends StatefulWidget {
  const RenameSubtaskDialog({super.key, required this.initialName});

  final String initialName;

  static Future<String?> show(BuildContext context, String initialName) {
    return showDialog<String>(
      context: context,
      builder: (_) => RenameSubtaskDialog(initialName: initialName),
    );
  }

  @override
  State<RenameSubtaskDialog> createState() => _RenameSubtaskDialogState();
}

class _RenameSubtaskDialogState extends State<RenameSubtaskDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialName,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.of(context).pop(_controller.text);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.subtaskRename),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(labelText: l10n.subtaskNameHint),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.actionSave)),
      ],
    );
  }
}
