import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_spacing.dart';
import '../../theme/report_palette.dart';

/// Compact single-choice pills (replaces tabs/segmented buttons in cards).
class ChoicePills<T> extends StatelessWidget {
  const ChoicePills({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
  });

  final List<(T value, String label)> items;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final (value, label) in items)
          ChoiceChip(
            label: Text(label),
            selected: value == selected,
            showCheckmark: false,
            onSelected: (_) => onChanged(value),
            backgroundColor: context.rc.cardElevated,
            selectedColor: context.rc.accent.withValues(alpha: 0.3),
            side: BorderSide(
              color: value == selected
                  ? context.rc.accent
                  : context.rc.border,
            ),
            labelStyle: TextStyle(
              color: value == selected ? context.rc.text : context.rc.textMuted,
              fontSize: 13,
            ),
          ),
      ],
    );
  }
}
