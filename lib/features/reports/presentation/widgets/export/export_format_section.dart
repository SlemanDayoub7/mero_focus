import 'package:flutter/material.dart';

import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../data/export/export_data.dart';
import '../../theme/report_palette.dart';
import '../common/choice_pills.dart';
import 'export_format.dart';

/// Format / period / image-size pickers of the share sheet, including the
/// one-line hint under the format pills.
class ExportFormatSection extends StatelessWidget {
  const ExportFormatSection({
    super.key,
    required this.format,
    required this.range,
    required this.size,
    required this.onFormatChanged,
    required this.onRangeChanged,
    required this.onSizeChanged,
  });

  final ExportFormat format;
  final ExportRange range;
  final ExportImageSize size;
  final ValueChanged<ExportFormat> onFormatChanged;
  final ValueChanged<ExportRange> onRangeChanged;
  final ValueChanged<ExportImageSize> onSizeChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = AppTypography.caption.copyWith(color: context.rc.textMuted);
    final hint = switch (format) {
      ExportFormat.text => null,
      ExportFormat.image => l10n.reportsImageHint,
      ExportFormat.file => l10n.reportsFileHint,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.reportsChooseFormat, style: muted),
        const SizedBox(height: AppSpacing.xs),
        ChoicePills<ExportFormat>(
          items: [
            (ExportFormat.text, l10n.reportsFormatText),
            (ExportFormat.image, l10n.reportsFormatImage),
            (ExportFormat.file, l10n.reportsFormatFile),
          ],
          selected: format,
          onChanged: onFormatChanged,
        ),
        if (hint != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(hint, style: muted),
        ],
        const SizedBox(height: AppSpacing.md),
        Text(l10n.reportsPeriodFilter, style: muted),
        const SizedBox(height: AppSpacing.xs),
        ChoicePills<ExportRange>(
          items: [
            (ExportRange.week, l10n.reportsRangeWeek),
            (ExportRange.month, l10n.reportsLast30Days),
            (ExportRange.year, l10n.reportsRangeYear),
            (ExportRange.all, l10n.reportsRangeAll),
          ],
          selected: range,
          onChanged: onRangeChanged,
        ),
        if (format == ExportFormat.image) ...[
          const SizedBox(height: AppSpacing.md),
          Text(l10n.reportsImageSize, style: muted),
          const SizedBox(height: AppSpacing.xs),
          ChoicePills<ExportImageSize>(
            items: [
              (ExportImageSize.story, l10n.reportsSizeStory),
              (ExportImageSize.post, l10n.reportsSizePost),
            ],
            selected: size,
            onChanged: onSizeChanged,
          ),
        ],
      ],
    );
  }
}
