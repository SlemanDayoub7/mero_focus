import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../focus/domain/analytics/focus_analytics.dart';
import '../../../data/export/export_data.dart';
import '../../../data/export/report_sharer.dart';
import '../../../data/export/report_text_export.dart';
import '../../pages/report_image_preview_page.dart';
import '../../theme/report_palette.dart';
import 'export_format.dart';
import 'export_format_section.dart';
import 'export_items_picker.dart';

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
            ExportFormatSection(
              format: _format,
              range: _range,
              size: _size,
              onFormatChanged: (v) => setState(() => _format = v),
              onRangeChanged: (v) => setState(() => _range = v),
              onSizeChanged: (v) => setState(() => _size = v),
            ),
            const SizedBox(height: AppSpacing.md),
            ExportItemsPicker(
              items: _items,
              hideNames: _hideNames,
              onToggle: (item, on) => setState(() {
                if (on) {
                  _items.add(item);
                } else if (_items.length > 1) {
                  _items.remove(item);
                }
              }),
              onHideNamesChanged: (v) => setState(() => _hideNames = v),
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
