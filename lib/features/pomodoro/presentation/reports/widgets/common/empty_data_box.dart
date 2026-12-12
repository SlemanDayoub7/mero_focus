import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../core/widgets/collage/paper_surface.dart';
import '../../theme/report_palette.dart';

/// "Nothing here yet", printed on a small cut-out of paper instead of floating
/// loose in the card. The sticker shape makes an empty state feel intentionally
/// placed, not like a missing widget.
class EmptyDataBox extends StatelessWidget {
  const EmptyDataBox({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Center(
        child: PaperPatch(
          color: context.rc.cardElevated,
          seed: 9,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.inventory_2_outlined,
                size: 34,
                color: context.rc.textMuted,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                label,
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(color: context.rc.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
