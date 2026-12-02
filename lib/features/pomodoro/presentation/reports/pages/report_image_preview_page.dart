import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/l10n/l10n_context.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../export/capture_png.dart';
import '../export/export_data.dart';
import '../export/report_sharer.dart';
import '../theme/report_palette.dart';
import '../widgets/export/report_image_card.dart';

/// Preview of the shareable image, with a button that shares it.
class ReportImagePreviewPage extends ConsumerStatefulWidget {
  const ReportImagePreviewPage({
    super.key,
    required this.data,
    required this.options,
  });

  final ExportData data;
  final ExportOptions options;

  @override
  ConsumerState<ReportImagePreviewPage> createState() =>
      _ReportImagePreviewPageState();
}

class _ReportImagePreviewPageState extends ConsumerState<ReportImagePreviewPage> {
  final _boundaryKey = GlobalKey();
  bool _busy = false;

  Future<void> _share() async {
    final sharer = ref.read(reportSharerProvider);
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.reportsImageFailed;
    setState(() => _busy = true);
    try {
      final png = await capturePng(_boundaryKey);
      if (png == null) {
        messenger.showSnackBar(SnackBar(content: Text(failed)));
        return;
      }
      await sharer.shareFile(
        png,
        fileName: 'focus_report.png',
        mimeType: 'image/png',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.rc.bg,
      appBar: AppBar(
        backgroundColor: context.rc.bg,
        foregroundColor: context.rc.text,
        elevation: 0,
        title: Text(context.l10n.reportsPreviewImage),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Center(
                  child: FittedBox(
                    child: RepaintBoundary(
                      key: _boundaryKey,
                      child: ReportImageCard(
                        data: widget.data,
                        options: widget.options,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _busy ? null : _share,
                  icon: const Icon(Icons.ios_share),
                  label: Text(context.l10n.reportsShareImage),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
