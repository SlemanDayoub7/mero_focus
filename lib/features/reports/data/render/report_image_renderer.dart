import 'dart:typed_data';
import 'dart:ui' as ui;

import '../../domain/models/report_pdf_data.dart';
import 'report_page_painter.dart';

/// Draws a one-page A4 report with the Flutter text engine (so Arabic is
/// shaped and laid out correctly) and returns it as PNG bytes. The PDF just
/// wraps this image.
abstract final class ReportImageRenderer {
  static const double pageWidth = 595;
  static const double pageHeight = 842;
  static const double _scale = 3;

  static Future<Uint8List> renderPng(ReportPdfData data) async {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(
      recorder,
      const ui.Rect.fromLTWH(0, 0, pageWidth * _scale, pageHeight * _scale),
    );
    canvas.scale(_scale, _scale);
    ReportPagePainter(canvas, data.isRtl).paint(data);

    final picture = recorder.endRecording();
    final image = await picture.toImage(
      (pageWidth * _scale).round(),
      (pageHeight * _scale).round(),
    );
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) throw StateError('Could not encode the report image');
    return bytes.buffer.asUint8List();
  }
}
