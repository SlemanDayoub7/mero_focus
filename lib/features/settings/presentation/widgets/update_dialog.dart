import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/platform/external_links.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_text.dart';
import '../../domain/entities/app_update.dart';
import '../providers/update_providers.dart';

/// Shows the update prompt. Optional updates can be postponed with "Later";
/// mandatory ones only offer the download and cannot be dismissed.
Future<void> showUpdateDialog(
  BuildContext context, {
  required AppUpdate update,
  required bool mandatory,
  required List<String> supportedAbis,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => UpdateDialog(
      update: update,
      mandatory: mandatory,
      supportedAbis: supportedAbis,
    ),
  );
}

class UpdateDialog extends ConsumerStatefulWidget {
  const UpdateDialog({
    super.key,
    required this.update,
    required this.mandatory,
    required this.supportedAbis,
  });

  final AppUpdate update;
  final bool mandatory;
  final List<String> supportedAbis;

  @override
  ConsumerState<UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends ConsumerState<UpdateDialog> {
  bool _opening = false;
  bool _openFailed = false;

  Future<void> _openDownload() async {
    final url = widget.update.downloadForAbis(widget.supportedAbis);
    if (url == null) {
      setState(() => _openFailed = true);
      return;
    }
    setState(() {
      _opening = true;
      _openFailed = false;
    });
    final opened = await const ExternalLinks().open(Uri.parse(url));
    if (!mounted) return;
    if (opened) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _opening = false;
      _openFailed = true;
    });
  }

  Future<void> _later() async {
    await ref.read(updateControllerProvider.notifier).dismiss(widget.update);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final notes = widget.update.notesFor(
      Localizations.localeOf(context).languageCode,
    );

    return PopScope(
      canPop: !widget.mandatory,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && !widget.mandatory) {
          unawaited(
            ref.read(updateControllerProvider.notifier).dismiss(widget.update),
          );
        }
      },
      child: AlertDialog(
        icon: Icon(
          widget.mandatory
              ? Icons.system_update_rounded
              : Icons.new_releases_outlined,
          color: colors.primary,
        ),
        title: Text(
          widget.mandatory ? l10n.updateTitleRequired : l10n.updateTitle,
          textAlign: TextAlign.center,
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppText(
                l10n.updateDialogBody(widget.update.version),
                variant: AppTextVariant.body,
              ),
              if (notes != null) ...[
                const SizedBox(height: AppSpacing.md),
                AppText(
                  l10n.updateWhatsNew,
                  variant: AppTextVariant.bodyStrong,
                ),
                const SizedBox(height: AppSpacing.xs),
                AppText(notes, variant: AppTextVariant.caption),
              ],
              if (_openFailed) ...[
                const SizedBox(height: AppSpacing.md),
                AppText(
                  l10n.updateOpenFailed,
                  variant: AppTextVariant.caption,
                  color: AppColors.error,
                ),
              ],
            ],
          ),
        ),
        actions: [
          if (!widget.mandatory)
            TextButton(
              onPressed: _opening ? null : _later,
              child: Text(l10n.updateLater),
            ),
          FilledButton.icon(
            onPressed: _opening ? null : _openDownload,
            icon: _opening
                ? const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.download_rounded, size: 18),
            label: Text(l10n.updateNow),
          ),
        ],
      ),
    );
  }
}
