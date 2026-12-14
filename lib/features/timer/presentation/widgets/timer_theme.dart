import 'package:flutter/material.dart';

import '../../../../core/theme/app_font.dart';
import '../../../../core/theme/app_theme.dart';

/// The timer's own theme.
///
/// The timer artwork is a warm charcoal and salmon painting, so the screen is
/// always painted with the app's salmon accent and its own typography family.
/// Wrapping the timer in [TimerTheme] keeps the rest of the app untouched.
class TimerTheme extends StatelessWidget {
  const TimerTheme({super.key, required this.child});

  final Widget child;

  /// [AppTheme.darkFor] builds the whole component set, so the result is
  /// cached per typography family (Arabic / Latin).
  static final Map<String, ThemeData> _themes = <String, ThemeData>{};

  @override
  Widget build(BuildContext context) {
    final fontFamily = AppFonts.familyFor(Localizations.localeOf(context));
    final theme = _themes.putIfAbsent(
      fontFamily,
      () => AppTheme.darkFor(fontFamily: fontFamily),
    );

    return Theme(data: theme, child: child);
  }
}
