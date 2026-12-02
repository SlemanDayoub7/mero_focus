import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/l10n/l10n_context.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../domain/stats/focus_analytics.dart';
import '../../export/export_data.dart';
import '../../export/report_sharer.dart';
import '../../export/report_text_export.dart';
import '../../pages/report_image_preview_page.dart';
import '../../theme/report_palette.dart';
import '../../widgets/common/choice_pills.dart';

enum ExportFormat { text, image, file }

/// Share sheet: the user picks the format (text, image, file), the period and
/// exactly what to include.
Future<void> showReportExportSheet(
  BuildContext context, {
  required FocusAnalytics analytics,
  ExportRange initialRange = ExportRange.month,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.rc.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) =>
        ExportSheet(analytics: analytics, initialRange: initialRange),
  );
}

class ExportSheet extends ConsumerStatefulWidget {
  const ExportSheet({
    super.key,
    required this.analytics,
    this.initialRange = ExportRange.month,
  });

  final FocusAnalytics analytics;
  final ExportRange initialRange;

  @override
  ConsumerState<ExportSheet> createState() => _ExportSheetState();
}

class _ExportSheetState extends ConsumerState<ExportSheet> {
  ExportFormat _format = ExportFormat.text;
  late ExportRange _range = widget.initialRange;
  ExportImageSize _size = ExportImageSize.story;
  final Set<ExportItem> _items = {...ExportItem.values};
  bool _hideNames = false;
  bool _busy = false;

  String _itemLabel(ExportItem item) {
    final l10n = context.l10n;
    return switch (item) {
      ExportItem.summary => l10n.reportsItemSummary,
      ExportItem.goal => l10n.reportsGoalAchievement,
      ExportItem.streak => l10n.reportsStreak,
      ExportItem.achievements => l10n.reportsTrackHours,
      ExportItem.labels => l10n.reportsItemTopTasks,
    };
  }

  Future<void> _run() async {
    final sharer = ref.read(reportSharerProvider);
    final navigator = Navigator.of(context);
    final subject = context.l10n.reportsShareTitle;
    final data = ExportData.compute(widget.analytics, _range);
    final options = ExportOptions(
      items: {..._items},
      range: _range,
      hideNames: _hideNames,
      imageSize: _size,
    );
    setState(() => _busy = true);
    try {
      switch (_format) {
        case ExportFormat.text:
          await sharer.shareText(
            buildShareText(context: context, data: data, options: options),
            subject: subject,
          );
          if (mounted) navigator.pop();
        case ExportFormat.file:
          final csv = buildDailyCsv(
            analytics: widget.analytics,
            data: data,
            options: options,
          );
          // A BOM lets Excel open Arabic/UTF-8 text correctly.
          await sharer.shareFile(
            Uint8List.fromList(utf8.encode('\uFEFF$csv')),
            fileName: 'focus_report_${_range.name}.csv',
            mimeType: 'text/csv',
            subject: subject,
          );
          if (mounted) navigator.pop();
        case ExportFormat.image:
          navigator.pop();
          unawaited(
            navigator.push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    ReportImagePreviewPage(data: data, options: options),
              ),
            ),
          );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String get _buttonLabel => switch (_format) {
    ExportFormat.text => context.l10n.reportsShareTextButton,
    ExportFormat.image => context.l10n.reportsPreviewImage,
    ExportFormat.file => context.l10n.reportsShareFileButton,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = AppTypography.caption.copyWith(color: context.rc.textMuted);
    final hint = switch (_format) {
      ExportFormat.text => null,
      ExportFormat.image => l10n.reportsImageHint,
      ExportFormat.file => l10n.reportsFileHint,
    };

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.reportsShareTooltip,
              style: AppTypography.title.copyWith(color: context.rc.text),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.reportsChooseFormat, style: muted),
            const SizedBox(height: AppSpacing.xs),
            ChoicePills<ExportFormat>(
              items: [
                (ExportFormat.text, l10n.reportsFormatText),
                (ExportFormat.image, l10n.reportsFormatImage),
                (ExportFormat.file, l10n.reportsFormatFile),
              ],
              selected: _format,
              onChanged: (v) => setState(() => _format = v),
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
              selected: _range,
              onChanged: (v) => setState(() => _range = v),
            ),
            if (_format == ExportFormat.image) ...[
              const SizedBox(height: AppSpacing.md),
              Text(l10n.reportsImageSize, style: muted),
              const SizedBox(height: AppSpacing.xs),
              ChoicePills<ExportImageSize>(
                items: [
                  (ExportImageSize.story, l10n.reportsSizeStory),
                  (ExportImageSize.post, l10n.reportsSizePost),
                ],
                selected: _size,
                onChanged: (v) => setState(() => _size = v),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Text(l10n.reportsWhatToInclude, style: muted),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final item in ExportItem.values)
                  FilterChip(
                    label: Text(_itemLabel(item)),
                    selected: _items.contains(item),
                    onSelected: (on) => setState(() {
                      if (on) {
                        _items.add(item);
                      } else if (_items.length > 1) {
                        _items.remove(item);
                      }
                    }),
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
              value: _hideNames,
              onChanged: (v) => setState(() => _hideNames = v),
              title: Text(
                l10n.reportsHideNames,
                style: AppTypography.body.copyWith(color: context.rc.text),
              ),
              subtitle: Text(l10n.reportsHideNamesHint, style: muted),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              onPressed: _busy ? null : _run,
              icon: const Icon(Icons.ios_share),
              label: Text(_buttonLabel),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(AppSpacing.minTouchTarget),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
