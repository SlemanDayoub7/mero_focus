import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text.dart';
import '../providers/update_providers.dart';
import 'update_dialog.dart';

/// Manual update check on the About page. Tapping it fetches the manifest,
/// reports the result inline, and opens the update prompt when a newer
/// release exists.
class UpdateCheckCard extends ConsumerWidget {
  const UpdateCheckCard({super.key});

  Future<void> _check(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(updateControllerProvider.notifier);
    await controller.check(manual: true);
    if (!context.mounted) return;
    final state = ref.read(updateControllerProvider);
    final latest = state.latest;
    if (!state.hasUpdate || latest == null) return;
    await showUpdateDialog(
      context,
      update: latest,
      mandatory: state.isMandatory,
      supportedAbis: state.supportedAbis,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(updateControllerProvider);
    final latest = state.latest;
    final hasUpdate = state.hasUpdate && latest != null;

    final String hint;
    Color? hintColor;
    if (state.checking) {
      hint = l10n.updateChecking;
    } else if (hasUpdate) {
      hint = l10n.updateAvailableHint(latest.version);
      hintColor = AppColors.paper;
    } else if (state.failed) {
      hint = l10n.updateCheckFailed;
      hintColor = AppColors.error;
    } else if (state.checked) {
      hint = l10n.updateUpToDate;
    } else {
      hint = l10n.updateCheckHint;
    }

    return AppCard(
      onTap: state.checking ? null : () => unawaited(_check(context, ref)),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.elevated,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: const Icon(
              Icons.system_update_alt_rounded,
              size: 22,
              color: AppColors.paper,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  l10n.updateCheckTitle,
                  variant: AppTextVariant.bodyStrong,
                  color: hasUpdate ? AppColors.paper : null,
                ),
                const SizedBox(height: AppSpacing.xs),
                AppText(
                  hint,
                  variant: AppTextVariant.caption,
                  color: hintColor,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          if (state.checking)
            const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.inkMuted,
              ),
            )
          else
            const Icon(
              Icons.chevron_right,
              size: 18,
              color: AppColors.inkMuted,
            ),
        ],
      ),
    );
  }
}
