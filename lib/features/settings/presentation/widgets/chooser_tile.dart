import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_text.dart';

/// A glass card that shows the current choice and opens its list on tap.
class ChooserTile extends StatelessWidget {
  const ChooserTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Card(
        margin: EdgeInsets.zero,
        child: ListTile(
          leading: Icon(icon, color: AppColors.ink),
          title: AppText(label, variant: AppTextVariant.body),
          subtitle: AppText(value, variant: AppTextVariant.caption),
          trailing: const Icon(Icons.chevron_right, color: AppColors.inkMuted),
          onTap: onTap,
        ),
      ),
    );
  }
}
