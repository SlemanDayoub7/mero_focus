import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_text.dart';

/// A 48 dp selection row: a check and a tinted surface mark the current
/// choice without relying on the radio dot alone.
class ChoiceRow<T> extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.label,
    required this.value,
    required this.selected,
  });

  final String label;
  final T value;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
      child: RadioListTile<T>(
        value: value,
        selected: selected,
        selectedTileColor: colors.primaryContainer,
        title: AppText(label, variant: AppTextVariant.body),
        secondary: Visibility(
          visible: selected,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: const Icon(Icons.check, size: 20, color: AppColors.ink),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
      ),
    );
  }
}
