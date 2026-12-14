import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// A visually quiet, grouped glass bar for everything that is not the timer's
/// primary action. Each control keeps a 48 dp target and a localised tooltip,
/// so the icons are labelled for both sighted and screen-reader users.
class TimerSecondaryActions extends StatelessWidget {
  const TimerSecondaryActions({
    super.key,
    required this.onStyle,
    required this.onFullscreen,
    required this.onSettings,
    required this.onMore,
  });

  final VoidCallback onStyle;
  final VoidCallback onFullscreen;
  final VoidCallback onSettings;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Semantics(
      container: true,
      child: Center(
        child: Container(
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppSpacing.radiusPaper),
            border: Border.all(color: AppColors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: l10n.timerStyle,
                  icon: const Icon(Icons.palette_outlined),
                  onPressed: onStyle,
                ),
                IconButton(
                  tooltip: l10n.timerFullscreen,
                  icon: const Icon(Icons.fullscreen),
                  onPressed: onFullscreen,
                ),
                IconButton(
                  tooltip: l10n.timerSettings,
                  icon: const Icon(Icons.tune),
                  onPressed: onSettings,
                ),
                IconButton(
                  tooltip: l10n.actionMore,
                  icon: const Icon(Icons.more_horiz),
                  onPressed: onMore,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
