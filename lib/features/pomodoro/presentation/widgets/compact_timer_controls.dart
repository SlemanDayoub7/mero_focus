import 'package:flutter/material.dart';
import 'package:mero_focus/core/widgets/app_text.dart';

import '../../../../core/theme/app_spacing.dart';

/// Primary action (and, when relevant, a secondary one) as compact,
/// text-sized buttons side by side.
///
/// The row has a fixed height and only grows/shrinks *horizontally* when the
/// secondary button appears, so nothing above or below it ever moves.
class CompactTimerControls extends StatelessWidget {
  const CompactTimerControls({
    super.key,
    required this.primaryLabel,
    required this.onPrimary,
    this.primaryIcon,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String primaryLabel;
  final IconData? primaryIcon;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  static const double _height = 52;

  @override
  Widget build(BuildContext context) {
    const shape = StadiumBorder();
    const padding = EdgeInsets.symmetric(horizontal: 22);
    const minSize = Size(0, 44);

    final hasSecondary = secondaryLabel != null && onSecondary != null;

    return SizedBox(
      height: _height,
      child: Center(
        child: AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FilledButton(
                onPressed: onPrimary,
                style: FilledButton.styleFrom(shape: shape),
                child: AppText(
                  primaryLabel,
                  variant: AppTextVariant.bodyStrong,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
              if (hasSecondary) ...[
                const SizedBox(width: AppSpacing.sm),
                OutlinedButton(
                  onPressed: onSecondary,
                  style: OutlinedButton.styleFrom(shape: shape),
                  child: AppText(
                    secondaryLabel!,
                    variant: AppTextVariant.bodyStrong,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
