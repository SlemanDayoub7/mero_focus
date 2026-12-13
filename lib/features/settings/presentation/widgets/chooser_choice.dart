import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_text.dart';

/// One option inside a chooser list.
class ChooserChoice extends StatelessWidget {
  const ChooserChoice({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      selected: selected,
      selectedTileColor: context.colors.primaryContainer,
      title: AppText(label, variant: AppTextVariant.body),
      trailing: selected ? const Icon(Icons.check, color: AppColors.ink) : null,
      onTap: () {
        Navigator.of(context).pop();
        onSelected();
      },
    );
  }
}
