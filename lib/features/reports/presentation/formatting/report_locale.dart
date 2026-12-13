import 'package:flutter/material.dart';

extension ReportLocale on BuildContext {
  /// Locale string for intl date formatting (e.g. "ar", "en").
  String get reportLocale => Localizations.localeOf(this).toString();
}
