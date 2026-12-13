import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Wraps the rendered report page (PNG) in a single-page A4 PDF.
abstract final class ReportPdfDocument {
  static Future<Uint8List> build(Uint8List png) async {
    final document = pw.Document();
    final image = pw.MemoryImage(png);
    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.Image(image, fit: pw.BoxFit.fill),
      ),
    );
    return document.save();
  }
}
