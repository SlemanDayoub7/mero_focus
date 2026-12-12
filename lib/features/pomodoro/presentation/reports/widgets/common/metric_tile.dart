import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../core/widgets/collage/paper_number.dart';
import '../../theme/report_palette.dart';

/// One headline number of the reports.
///
/// The value is printed as paper: a warm ink with a hard, darker under-print,
/// so a row of metrics reads like three cut-outs instead of a dashboard. The
/// label stays as ordinary text, because it is copy, not a mark.
class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.value,
    required this.label,
    required this.accentColor,
  });

  final String value;
  final String label;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: PaperText(
            value,
            maxLines: 1,
            softWrap: false,
            textAlign: TextAlign.center,
            style: AppTypography.heading.copyWith(color: accentColor),
            shade: AppColors.underPrint(accentColor, 0.52),
            shadowOffset: const Offset(0, 2),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.caption.copyWith(color: context.rc.textMuted),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
