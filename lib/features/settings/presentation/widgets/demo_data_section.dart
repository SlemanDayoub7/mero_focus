import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text.dart';

/// Dev-only action that fills every local section with sample content.
///
/// It is intentionally a flat card, like the other settings rows, and is
/// hidden in release builds by the parent page.
class DemoDataSection extends StatelessWidget {
  const DemoDataSection({super.key, required this.onGenerate});

  final VoidCallback onGenerate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppText(l10n.demoDataSection, variant: AppTextVariant.title),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          onTap: onGenerate,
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
                  Icons.science_outlined,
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
                      l10n.demoDataGenerate,
                      variant: AppTextVariant.body,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppText(
                      l10n.demoDataSubtitle,
                      variant: AppTextVariant.caption,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Icon(Icons.play_arrow_rounded, color: AppColors.inkMuted),
            ],
          ),
        ),
      ],
    );
  }
}
