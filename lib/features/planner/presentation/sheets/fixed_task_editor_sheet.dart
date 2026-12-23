import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../focus/domain/entities/task.dart';
import '../controllers/planner_actions.dart';

/// Creates a new fixed task: an ordinary task kept in the quick-access strip.
class FixedTaskEditorSheet extends ConsumerStatefulWidget {
  const FixedTaskEditorSheet({super.key});

  @override
  ConsumerState<FixedTaskEditorSheet> createState() =>
      _FixedTaskEditorSheetState();
}

class _FixedTaskEditorSheetState extends ConsumerState<FixedTaskEditorSheet> {
  final TextEditingController _controller = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _controller.text.trim();
    if (name.isEmpty || _saving) return;

    setState(() => _saving = true);
    try {
      await ref
          .read(plannerActionsProvider)
          .addTask(Task(title: name, createdAt: DateTime.now(), isFixed: true));
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.errorGeneric)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        MediaQuery.of(context).viewInsets.bottom + AppSpacing.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.subjectsNew, style: context.textStyles.titleLarge),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => unawaited(_save()),
            decoration: InputDecoration(labelText: l10n.subjectsNameHint),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              AppButton(
                label: l10n.actionCancel,
                isSecondary: true,
                onPressed: _saving ? null : () => Navigator.of(context).pop(),
              ),
              const Spacer(),
              AppButton(
                label: _saving ? l10n.statusSaving : l10n.actionAdd,
                onPressed: _saving ? null : () => unawaited(_save()),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
