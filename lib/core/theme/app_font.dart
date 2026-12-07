import 'package:flutter/widgets.dart';

/// The two typefaces bundled with Mero Focus.
///
/// Arabic UI uses IBM Plex Sans Arabic and English UI uses IBM Plex Sans: both
/// are the same family design, so the app keeps one voice in either language.
/// There is deliberately no runtime font picker; the locale decides the
/// family and both are declared in `pubspec.yaml`.
abstract final class AppFonts {
  /// Family for Arabic content.
  static const String arabic = 'IBMPlexSansArabic';

  /// Family for Latin content.
  static const String latin = 'IBMPlexSans';

  /// The family to use for [locale]; Arabic is the default.
  static String familyFor(Locale locale) =>
      locale.languageCode == 'en' ? latin : arabic;
}
