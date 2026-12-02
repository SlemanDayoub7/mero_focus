import 'package:flutter/material.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/l10n/l10n_context.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../theme/report_palette.dart';

/// Small ⓘ button that opens a bottom sheet explaining a metric.
class InfoButton extends StatelessWidget {
  const InfoButton({super.key, required this.title, this.body, this.content});

  final String title;

  /// Simple text explanation. Use [content] for richer layouts.
  final String? body;
  final Widget? content;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      visualDensity: VisualDensity.compact,
      tooltip: context.l10n.reportsInfoTooltip,
      icon: Icon(
        Icons.info_outline,
        size: 20,
        color: context.rc.textMuted,
      ),
      onPressed: () => showInfoSheet(
        context,
        title: title,
        child:
            content ??
            Text(
              body ?? '',
              style: AppTypography.body.copyWith(color: context.rc.text),
            ),
      ),
    );
  }
}

Future<void> showInfoSheet(
  BuildContext context, {
  required String title,
  required Widget child,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.rc.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(sheetContext).size.height * 0.85,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: AppTypography.title.copyWith(color: context.rc.text),
              ),
              const SizedBox(height: AppSpacing.md),
              child,
            ],
          ),
        ),
      ),
    ),
  );
}
