import 'package:flutter/material.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/l10n/l10n_context.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../theme/report_palette.dart';
import '../../widgets/charts/label_distribution.dart';
import '../../widgets/common/empty_data_box.dart';
import '../../widgets/common/report_card.dart';

/// How focus time splits across tasks/labels in the selected range.
class TimeDistributionCard extends StatelessWidget {
  const TimeDistributionCard({
    super.key,
    required this.entries,
    required this.untitledLabel,
  });

  /// Seconds per label, sorted from the largest.
  final List<MapEntry<String, int>> entries;
  final String untitledLabel;

  @override
  Widget build(BuildContext context) {
    return ReportCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.reportsTimeDistribution,
            style: AppTypography.title.copyWith(color: context.rc.text),
          ),
          const SizedBox(height: AppSpacing.md),
          if (entries.isEmpty)
            EmptyDataBox(label: context.l10n.reportsNoData)
          else
            LabelDistribution(entries: entries, untitled: untitledLabel),
        ],
      ),
    );
  }
}
