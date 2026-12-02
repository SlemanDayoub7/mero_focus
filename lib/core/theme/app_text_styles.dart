import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

/// The single text theme used by every Material widget in the app.
///
/// Keeping one [TextTheme] avoids the old split between `AppTypography` and
/// widget defaults: explicit `Text(...)` styles inherit these sizes, and
/// user-selected text scaling still applies on top of them.
abstract final class AppTextStyles {
  static TextTheme themeFor(ColorScheme scheme, {String? fontFamily}) {
    TextStyle styled(TextStyle base, Color color) =>
        base.copyWith(color: color, fontFamily: fontFamily);
    return TextTheme(
      displayLarge: styled(AppTypography.display, scheme.onSurface),
      displayMedium: styled(AppTypography.heading, scheme.onSurface),
      displaySmall: styled(AppTypography.title, scheme.onSurface),
      headlineLarge: styled(AppTypography.heading, scheme.onSurface),
      headlineMedium: styled(AppTypography.title, scheme.onSurface),
      headlineSmall: styled(AppTypography.title, scheme.onSurface),
      titleLarge: styled(AppTypography.title, scheme.onSurface),
      titleMedium: styled(AppTypography.bodyStrong, scheme.onSurface),
      titleSmall: styled(AppTypography.label, scheme.onSurface),
      bodyLarge: styled(AppTypography.body, scheme.onSurface),
      bodyMedium: styled(AppTypography.body, scheme.onSurface),
      bodySmall: styled(AppTypography.caption, scheme.onSurfaceVariant),
      labelLarge: styled(AppTypography.bodyStrong, scheme.onSurface),
      labelMedium: styled(AppTypography.label, scheme.onSurface),
      labelSmall: styled(AppTypography.caption, scheme.onSurfaceVariant),
    );
  }

  static TextTheme get light => themeFor(AppColors.light);

  static TextTheme get dark => themeFor(AppColors.dark);
}
