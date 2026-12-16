import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text.dart';

/// A single-row language switch: the selected language uses the brand salmon,
/// the other stays quiet. One tap switches immediately.
///
/// The two segments always read left-to-right — `العربية | English` — even in
/// an RTL layout, so the control never appears mirrored between languages.
class LanguageToggle extends StatelessWidget {
  const LanguageToggle({
    super.key,
    required this.icon,
    required this.label,
    required this.arabicLabel,
    required this.englishLabel,
    required this.isArabic,
    required this.onSelectArabic,
    required this.onSelectEnglish,
  });

  final IconData icon;
  final String label;
  final String arabicLabel;
  final String englishLabel;
  final bool isArabic;
  final VoidCallback onSelectArabic;
  final VoidCallback onSelectEnglish;

  @override
  Widget build(BuildContext context) {
    return AppCard(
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
            child: Icon(icon, size: 22, color: AppColors.paper),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: AppText(
              label,
              variant: AppTextVariant.body,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Segment(
                  label: arabicLabel,
                  selected: isArabic,
                  onTap: onSelectArabic,
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(AppSpacing.radiusInner),
                  ),
                ),
                _Segment(
                  label: englishLabel,
                  selected: !isArabic,
                  onTap: onSelectEnglish,
                  borderRadius: const BorderRadius.horizontal(
                    right: Radius.circular(AppSpacing.radiusInner),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.borderRadius,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? AppColors.onAccent : AppColors.inkMuted;
    return Material(
      color: selected ? AppColors.paper : AppColors.elevated,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius,
        side: BorderSide(
          color: selected ? AppColors.paper : AppColors.border,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
            minWidth: 52,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  color: foreground,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
