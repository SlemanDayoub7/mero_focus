import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../core/widgets/collage/paper_number.dart';
import '../../theme/report_palette.dart';

class SubStatBox extends StatelessWidget {
  const SubStatBox({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    this.badge,
  });

  final String title;
  final String value;
  final String? subtitle;

  /// Optional widget shown under the value (e.g. a [DeltaChip]).
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: context.rc.cardElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: context.rc.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(color: context.rc.textMuted),
          ),
          const SizedBox(height: 4),
          // Shrinks long durations ("12 h 30 min") instead of cutting them
          // with an ellipsis.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: PaperText(
              value,
              maxLines: 1,
              softWrap: false,
              style: AppTypography.title.copyWith(color: context.rc.accent),
              shade: AppColors.underPrint(context.rc.accent, 0.52),
              shadowOffset: const Offset(0, 2),
            ),
          ),
          if (badge != null || subtitle != null) ...[
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ?badge,
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: AppTypography.caption.copyWith(
                      color: context.rc.textMuted,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
