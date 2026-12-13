import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// How the app hands text and files to the system share sheet.
/// Override [reportSharerProvider] in tests or to change the implementation.
abstract interface class ReportSharer {
  Future<void> shareText(String text, {String? subject});

  Future<void> shareFile(
    Uint8List bytes, {
    required String fileName,
    required String mimeType,
    String? subject,
  });
}

/// Real implementation on top of `share_plus`.
class SharePlusReportSharer implements ReportSharer {
  const SharePlusReportSharer();

  @override
  Future<void> shareText(String text, {String? subject}) async {
    await SharePlus.instance.share(ShareParams(text: text, subject: subject));
  }

  @override
  Future<void> shareFile(
    Uint8List bytes, {
    required String fileName,
    required String mimeType,
    String? subject,
  }) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: mimeType, name: fileName)],
        fileNameOverrides: [fileName],
        subject: subject,
      ),
    );
  }
}

final reportSharerProvider = Provider<ReportSharer>(
  (ref) => const SharePlusReportSharer(),
);
