import 'dart:async';

import 'package:flutter/material.dart';

import '../extensions/context_extensions.dart';
import '../l10n/l10n_context.dart';
import '../theme/app_spacing.dart';

/// Quick-add row for a plain task.
///
/// The widget owns only the text field and its pending state; creating the
/// task is injected through [onCreate], so the same control can be used by the
/// planner and the timer without either feature importing the other.
class AddTaskField extends StatefulWidget {
  const AddTaskField({
    super.key,
    required this.onCreate,
    this.onAdded,
    this.focusNode,
    this.autofocus = false,
  });

  /// Persists the trimmed title and returns the new task id.
  final Future<String> Function(String title) onCreate;

  final ValueChanged<String>? onAdded;

  /// Lets the planner focus the field from an empty-state action.
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<AddTaskField> createState() => _AddTaskFieldState();
}

class _AddTaskFieldState extends State<AddTaskField> {
  final _controller = TextEditingController();
  bool _adding = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final title = _controller.text.trim();
    if (title.isEmpty || _adding) return;

    setState(() => _adding = true);
    try {
      final id = await widget.onCreate(title);
      _controller.clear();
      widget.onAdded?.call(id);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.errorGeneric)));
      }
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            focusNode: widget.focusNode,
            autofocus: widget.autofocus,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => unawaited(_add()),
            decoration: InputDecoration(
              hintText: l10n.tasksAddHint,
              suffixIcon: _adding
                  ? Semantics(
                      label: l10n.statusSaving,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: SizedBox(
                          width: AppSpacing.md,
                          height: AppSpacing.md,
                          child: CircularProgressIndicator(
                            color: context.colors.primary,
                            strokeWidth: 2,
                          ),
                        ),
                      ),
                    )
                  : null,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Semantics(
          button: true,
          enabled: !_adding,
          label: l10n.actionAdd,
          child: IconButton.filled(
            tooltip: l10n.actionAdd,
            icon: const Icon(Icons.add),
            // The global icon-button theme paints icons with ink; a filled
            // accent action carries on-primary (near-black) instead.
            style: IconButton.styleFrom(
              foregroundColor: context.colors.onPrimary,
            ),
            onPressed: _adding ? null : () => unawaited(_add()),
          ),
        ),
      ],
    );
  }
}
