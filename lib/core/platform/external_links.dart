import 'package:flutter/services.dart';

/// Opens web links in the device's browser.
///
/// The host already owns a small set of MethodChannels, so opening a link
/// stays native instead of pulling in a URL-launcher plugin. Returns false
/// when no app can handle the link or the channel is unavailable (tests).
class ExternalLinks {
  const ExternalLinks();

  static const MethodChannel _channel = MethodChannel(
    'mero_focus/external_links',
  );

  Future<bool> open(Uri uri) async {
    try {
      final opened = await _channel.invokeMethod<bool>(
        'openUrl',
        <String, Object>{'url': uri.toString()},
      );
      return opened ?? false;
    } catch (_) {
      return false;
    }
  }
}
