import 'package:flutter/material.dart';

/// Project-specific design values that are not part of Material's
/// [ColorScheme]. Always consumed via `context.appTheme`.
@immutable
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  const AppThemeExtension({
    required this.focusPrimary,
    required this.spacingUnit,
  });

  /// Primary color of the focus/timer experience.
  final Color focusPrimary;

  /// Base spacing unit; all spacing is a multiple of this value.
  final double spacingUnit;

  @override
  AppThemeExtension copyWith({Color? focusPrimary, double? spacingUnit}) {
    return AppThemeExtension(
      focusPrimary: focusPrimary ?? this.focusPrimary,
      spacingUnit: spacingUnit ?? this.spacingUnit,
    );
  }

  @override
  AppThemeExtension lerp(ThemeExtension<AppThemeExtension>? other, double t) {
    if (other is! AppThemeExtension) return this;
    return AppThemeExtension(
      focusPrimary: Color.lerp(focusPrimary, other.focusPrimary, t)!,
      spacingUnit: spacingUnit + (other.spacingUnit - spacingUnit) * t,
    );
  }
}

/// Unified access to [AppThemeExtension]; never call
/// `Theme.of(context).extension<AppThemeExtension>()` directly.
extension AppThemeContext on BuildContext {
  AppThemeExtension get appTheme =>
      Theme.of(this).extension<AppThemeExtension>()!;
}
