import 'package:flutter/material.dart';

import '../../../../../core/theme/app_spacing.dart';
import '../../theme/report_palette.dart';

/// Pill used to filter the session history (type, unfinished, labels).
class ReportFilterChip extends StatelessWidget {
  const ReportFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        backgroundColor: context.rc.cardElevated,
        selectedColor: context.rc.accent.withValues(alpha: 0.3),
        side: BorderSide(
          color: selected ? context.rc.accent : context.rc.border,
        ),
        labelStyle: TextStyle(
          color: selected ? context.rc.text : context.rc.textMuted,
        ),
      ),
    );
  }
}
