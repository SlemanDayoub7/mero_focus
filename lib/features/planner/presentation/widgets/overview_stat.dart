import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/collage/paper_number.dart';

/// One figure in the planner overview footer (to do, estimated, elapsed).
///
/// The visible text is excluded from semantics so screen readers get the
/// caller's single, complete label instead of value and label separately.
class OverviewStat extends StatelessWidget {
  const OverviewStat({
    super.key,
    required this.value,
    required this.label,
    required this.semantics,
  });

  final String value;
  final String label;
  final String semantics;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        container: true,
        label: semantics,
        child: ExcludeSemantics(
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: PaperText(
                  value,
                  maxLines: 1,
                  softWrap: false,
                  style: AppTypography.title.copyWith(color: AppColors.ink),
                  shade: AppColors.underPrint(
                    Theme.of(context).colorScheme.primary,
                    0.42,
                  ),
                  shadowOffset: const Offset(0, 2),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTypography.label.copyWith(
                  color: AppColors.inkMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
