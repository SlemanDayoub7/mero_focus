import 'package:flutter/widgets.dart';

import '../../../../../core/l10n/l10n_context.dart';
import '../../../data/export/export_data.dart';

/// Localised name of one exportable report item.
String exportItemLabel(BuildContext context, ExportItem item) {
  final l10n = context.l10n;
  return switch (item) {
    ExportItem.summary => l10n.reportsItemSummary,
    ExportItem.goal => l10n.reportsGoalAchievement,
    ExportItem.streak => l10n.reportsStreak,
    ExportItem.achievements => l10n.reportsTrackHours,
    ExportItem.labels => l10n.reportsItemTopTasks,
  };
}
