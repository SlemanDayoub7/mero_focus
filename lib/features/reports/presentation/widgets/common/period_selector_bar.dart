import 'package:flutter/material.dart';

import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../domain/models/report_period.dart';
import '../../theme/report_palette.dart';

class PeriodSelectorBar extends StatelessWidget {
  const PeriodSelectorBar({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final ReportPeriod selected;
  final ValueChanged<ReportPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    final items = <(ReportPeriod, String)>[
      (ReportPeriod.day, context.l10n.reportsPeriodDay),
      (ReportPeriod.week, context.l10n.reportsPeriodWeek),
      (ReportPeriod.month, context.l10n.reportsPeriodMonth),
      (ReportPeriod.allTime, context.l10n.reportsTotalLabel),
    ];

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: context.rc.cardElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: context.rc.border),
      ),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => onChanged(item.$1),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 2,
                  ),
                  decoration: BoxDecoration(
                    color: selected == item.$1
                        ? context.rc.card
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    item.$2,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: selected == item.$1
                          ? context.rc.text
                          : context.rc.textMuted,
                      fontWeight: selected == item.$1
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
