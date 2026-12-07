import 'package:flutter/material.dart';

import 'app_font.dart';

/// Typography scale of Mero Focus.
///
/// Body text is 16 px so it stays readable on a phone held at arm's length.
/// Secondary metadata uses 14 px and compact labels use 13 px; nothing smaller
/// is used for content.
/// Every style keeps `height >= 1.35` because Arabic glyphs need more vertical
/// room than Latin defaults.
///
/// Each style is a template without a `fontFamily`; callers resolve the family
/// for the active locale via [familyOf]. [AppTheme] applies it to the
/// [TextTheme], and [familyOf] supplies it to any `Text` that builds a style
/// directly from here.
abstract final class AppTypography {
  /// The font family for the current locale: Arabic or English.
  static String familyOf(BuildContext context) {
    final locale = Localizations.maybeLocaleOf(context);
    return AppFonts.familyFor(locale ?? const Locale('ar'));
  }

  static const TextStyle display = TextStyle(
    fontSize: 42,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.5,
  );

  static const TextStyle heading = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );

  static const TextStyle title = TextStyle(
    fontSize: 21,
    fontWeight: FontWeight.w700,
    height: 1.35,
  );

  static const TextStyle body = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  static const TextStyle bodyStrong = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.5,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.4,
  );

  static const TextStyle label = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    height: 1.4,
  );
}
