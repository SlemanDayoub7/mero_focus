import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../controllers/background_session_controller.dart';

typedef _Status = ({
  IconData icon,
  String label,
  Color foreground,
  Color background,
});

/// The floating-timer and battery-optimization controls, shared by the
/// dedicated permissions page and the Settings tab so the status of both
/// permissions is always visible.
class BackgroundPermissionsSection extends ConsumerWidget {
  const BackgroundPermissionsSection({super.key, this.showIntro = true});

  final bool showIntro;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controller = ref.read(backgroundSessionProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showIntro) ...[
          AppText(
            l10n.backgroundPermissionsIntro,
            variant: AppTextVariant.caption,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        _PermissionCard(
          icon: Icons.picture_in_picture_alt_outlined,
          title: l10n.overlayPermissionTitle,
          body: l10n.overlayPermissionBody,
          value: ref.watch(overlayPermissionGrantedProvider),
          actionLabel: l10n.overlayPermissionAction,
          onRetry: () => ref.invalidate(overlayPermissionGrantedProvider),
          onRequest: () => unawaited(controller.requestOverlayPermission()),
        ),
        const SizedBox(height: AppSpacing.sm),
        _PermissionCard(
          icon: Icons.battery_saver_outlined,
          title: l10n.batteryExemptionTitle,
          body: l10n.batteryExemptionBody,
          value: ref.watch(batteryExemptionGrantedProvider),
          actionLabel: l10n.batteryExemptionAction,
          onRetry: () => ref.invalidate(batteryExemptionGrantedProvider),
          onRequest: () => unawaited(controller.requestBatteryExemption()),
        ),
      ],
    );
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.value,
    required this.actionLabel,
    required this.onRetry,
    required this.onRequest,
  });

  final IconData icon;
  final String title;
  final String body;
  final AsyncValue<bool> value;
  final String actionLabel;
  final VoidCallback onRetry;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = value;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.elevated,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusInner),
                ),
                child: Icon(icon, size: 20, color: AppColors.paper),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppText(title, variant: AppTextVariant.bodyStrong),
              ),
              const SizedBox(width: AppSpacing.sm),
              _StatusPill(status: _statusOf(current, l10n)),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppText(body, variant: AppTextVariant.caption),
          if (current.hasError) ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n.actionRetry,
              icon: Icons.refresh,
              isSecondary: true,
              onPressed: onRetry,
            ),
          ] else if (current is AsyncData<bool> && !current.value) ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: actionLabel,
              isSecondary: true,
              onPressed: onRequest,
            ),
          ],
        ],
      ),
    );
  }
}

_Status _statusOf(AsyncValue<bool> value, AppLocalizations l10n) => value.when(
  data: (granted) => granted
      ? (
          icon: Icons.check_circle_outline,
          label: l10n.statusEnabled,
          foreground: AppColors.success,
          background: AppColors.tint(AppColors.success, 0.12),
        )
      : (
          icon: Icons.radio_button_unchecked,
          label: l10n.statusDisabled,
          foreground: AppColors.inkMuted,
          background: AppColors.elevated,
        ),
  loading: () => (
    icon: Icons.hourglass_empty,
    label: l10n.statusLoading,
    foreground: AppColors.inkMuted,
    background: AppColors.elevated,
  ),
  error: (_, _) => (
    icon: Icons.error_outline,
    label: l10n.errorLoadFailed,
    foreground: AppColors.error,
    background: AppColors.errorContainer,
  ),
);

/// Status is always an icon plus a word, never colour alone.
class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final _Status status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: status.background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: 14, color: status.foreground),
          const SizedBox(width: AppSpacing.xs),
          AppText(
            status.label,
            variant: AppTextVariant.label,
            color: status.foreground,
          ),
        ],
      ),
    );
  }
}
