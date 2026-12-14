import 'package:flutter/material.dart';

import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../data/export/export_data.dart';
import '../../theme/report_palette.dart';
import 'export_item_labels.dart';

/// "What to include" block of the share sheet: one filter chip per item plus
/// the hide-names switch.
class ExportItemsPicker extends StatelessWidget {
  const ExportItemsPicker({
    super.key,
    required this.items,
    required this.onToggle,
    required this.hideNames,
    required this.onHideNamesChanged,
  });

  final Set<ExportItem> items;
  final void Function(ExportItem item, bool selected) onToggle;
  final bool hideNames;
  final ValueChanged<bool> onHideNamesChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = AppTypography.caption.copyWith(color: context.rc.textMuted);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.reportsWhatToInclude, style: muted),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final item in ExportItem.values)
              FilterChip(
                label: Text(exportItemLabel(context, item)),
                selected: items.contains(item),
                onSelected: (on) => onToggle(item, on),
                backgroundColor: context.rc.cardElevated,
                selectedColor: context.rc.accent.withValues(alpha: 0.3),
                checkmarkColor: context.rc.text,
                side: BorderSide(color: context.rc.border),
                labelStyle: TextStyle(color: context.rc.text),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: hideNames,
          onChanged: onHideNamesChanged,
          title: Text(
            l10n.reportsHideNames,
            style: AppTypography.body.copyWith(color: context.rc.text),
          ),
          subtitle: Text(l10n.reportsHideNamesHint, style: muted),
        ),
      ],
    );
  }
}
