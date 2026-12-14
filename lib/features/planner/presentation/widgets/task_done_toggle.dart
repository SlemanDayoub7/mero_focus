import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// Circular completion control: hollow outline while pending, filled accent
/// with a check once done. Kept at a 44 px tap target.
class TaskDoneToggle extends StatelessWidget {
  const TaskDoneToggle({
    super.key,
    required this.done,
    required this.tooltip,
    required this.onPressed,
  });

  final bool done;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        checked: done,
        label: tooltip,
        child: InkResponse(
          radius: 22,
          onTap: onPressed,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Center(
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: done ? colors.primary : Colors.transparent,
                  // A cut square, not a circle: the completion control is a
                  // small piece of paper and prints its own shadow.
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPaper),
                  border: Border.all(
                    color: done ? colors.primary : AppColors.outline,
                    width: 1.6,
                  ),
                  boxShadow: done
                      ? [
                          BoxShadow(
                            color: Color.lerp(
                              colors.primary,
                              AppColors.canvas,
                              0.45,
                            )!,
                            offset: const Offset(2, 2),
                          ),
                        ]
                      : null,
                ),
                child: done
                    ? Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: colors.onPrimary,
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
