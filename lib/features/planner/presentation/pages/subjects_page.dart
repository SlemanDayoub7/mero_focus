import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../focus/domain/entities/subject.dart';
import '../../../focus/presentation/providers/study_context_providers.dart';
import '../sheets/subject_editor_sheet.dart';
import 'subjects_body.dart';

/// Manage fixed tasks: the page keeps the app bar, the add button and the
/// editor entry point; [SubjectsBody] renders the list and its states.
class SubjectsPage extends ConsumerWidget {
  const SubjectsPage({super.key});

  void _openEditor(BuildContext context, {Subject? subject}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SubjectEditorSheet(subject: subject),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final subjectsAsync = ref.watch(subjectsProvider);

    return AppScaffold(
      appBar: AppAppBar(title: l10n.subjects),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.actionAdd,
        onPressed: () => _openEditor(context),
        child: const Icon(Icons.add),
      ),
      body: SubjectsBody(subjectsAsync: subjectsAsync),
    );
  }
}
