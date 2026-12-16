import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text.dart';
import 'app_mark.dart';
import 'version_label.dart';

/// Compact app identity at the top of Settings; tapping the card opens the
/// full About page.
class AboutSection extends StatelessWidget {
  const AboutSection({super.key, required this.onOpenAbout});

  final VoidCallback onOpenAbout;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppCard(
      onTap: onOpenAbout,
      child: Row(
        children: [
          const AppMark(size: 52),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(l10n.appName, variant: AppTextVariant.bodyStrong),
                const SizedBox(height: AppSpacing.xs),
                AppText(
                  l10n.settingsDeveloperName,
                  variant: AppTextVariant.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                const VersionLabel(),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          const Icon(Icons.chevron_right, color: AppColors.inkMuted),
        ],
      ),
    );
  }
}
