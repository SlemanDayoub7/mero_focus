import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// Compact play button that starts a focus session from a task or subtask.
///
/// It matches the task-card start action: a raised neutral chip with the
/// accent play glyph and a hairline border. Material's tonal blue is reserved
/// for charts, and the global icon-button ink foreground would otherwise make
/// the glyph near-white.
class FocusStartButton extends StatelessWidget {
  const FocusStartButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
    this.size = 40,
  });

  final String tooltip;
  final VoidCallback onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(Icons.play_arrow_rounded, size: size * 0.5),
      style: IconButton.styleFrom(
        backgroundColor: AppColors.elevated,
        foregroundColor: context.colors.primary,
        minimumSize: Size.square(size),
        maximumSize: Size.square(size),
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusInner),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
    );
  }
}
