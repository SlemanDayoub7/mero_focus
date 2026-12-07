import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/core_providers.dart';
import '../../../../core/theme/app_accent.dart';
import '../../../../core/theme/app_font.dart';
import '../../../../core/theme/app_theme.dart';

/// Timer-only accent.
///
/// The timer artwork is a warm charcoal and salmon painting, so the screen
/// uses the matching [AppAccent.peach] instead of the user's global accent.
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
      () => AppTheme.darkFor(AppAccent.peach, fontFamily: fontFamily),
    );

    return ProviderScope(
      overrides: [primaryAccentProvider.overrideWith(TimerAccentNotifier.new)],
      child: Theme(data: theme, child: child),
    );
  }
}

/// Pins [primaryAccentProvider] to the timer accent inside [TimerTheme]; it
/// never writes to storage, so the user's saved accent is preserved.
class TimerAccentNotifier extends PrimaryAccentNotifier {
  @override
  AppAccent build() => AppAccent.peach;
}
