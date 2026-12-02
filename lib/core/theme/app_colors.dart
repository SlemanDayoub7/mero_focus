import 'package:flutter/material.dart';

/// Global color system of Mero Focus.
///
/// The app uses **layered dark surfaces with a single vibrant accent**:
/// surfaces get lighter as they come closer to the user, and no shadows are
/// used. Contrast is carried by the surface steps plus 1 px borders.
///
/// Rules:
/// * Never use pure black or pure white as a surface.
/// * Cards are one step above the canvas; raised elements one step above
///   cards. Borders sit between the raised surface and the text.
/// * The accent is reserved for the hero number, the primary action, the
///   selected indicator and small highlights (roughly 10% of a screen).
/// * Accent fill always carries [onAccent] (near-black), never white: the
///   vibrant accents are too light for white text.
abstract final class AppColors {
  // ---------------------------------------------------------------------------
  // Surface elevation ramp
  // ---------------------------------------------------------------------------

  /// Deepest layer: the screen canvas.
  static const Color canvas = Color(0xFF0F0F11);

  /// Content cards and sheets sitting directly on the canvas.
  static const Color card = Color(0xFF1A1A1E);

  /// Controls inside a card: chips, tracks, inputs, inactive tabs.
  static const Color elevated = Color(0xFF242429);

  /// Hairline separation between a surface and the layer below it.
  static const Color border = Color(0xFF2C2C32);

  /// Slightly stronger outline for interactive boundaries (inputs, outlined
  /// buttons) that must stay visible on top of a filled surface.
  static const Color outline = Color(0xFF727280);

  // ---------------------------------------------------------------------------
  // Ink
  // ---------------------------------------------------------------------------

  /// Primary text: near-white, never pure white.
  static const Color ink = Color(0xFFF2F2F5);

  /// Secondary text, captions and metadata.
  static const Color inkMuted = Color(0xFF9E9EA8);

  /// Disabled text and de-emphasised icons.
  static const Color inkFaint = Color(0xFF6E6E78);

  // ---------------------------------------------------------------------------
  // Accents
  // ---------------------------------------------------------------------------

  /// Vibrant coral red — the default single accent.
  static const Color accent = Color(0xFFFF4B4B);

  /// Electric blue — used only for charts and secondary data series.
  static const Color accentAlt = Color(0xFF3B7BFF);

  /// Text and icons placed on top of an accent fill.
  static const Color onAccent = Color(0xFF0F0F11);

  // ---------------------------------------------------------------------------
  // Semantic states
  // ---------------------------------------------------------------------------

  static const Color success = Color(0xFF3BDB9A);
  static const Color warning = Color(0xFFF6AA28);
  static const Color error = Color(0xFFFF6B6B);
  static const Color errorContainer = Color(0xFF3A1A1A);
  static const Color onErrorContainer = Color(0xFFFFB4AB);

  /// Mix [color] into [surface] to build a tinted, opaque layer. Used for
  /// selected chips, phase pills and soft accents without transparency.
  static Color tint(Color color, double strength, {Color surface = card}) {
    return Color.alphaBlend(
      color.withValues(alpha: strength.clamp(0.0, 1.0)),
      surface,
    );
  }

  // ---------------------------------------------------------------------------
  // Dark scheme
  // ---------------------------------------------------------------------------

  /// The single scheme used by the app. Light mode is no longer offered:
  /// the product is deliberately a dark, low-glare focus app.
  static const ColorScheme dark = ColorScheme(
    brightness: Brightness.dark,
    primary: accent,
    onPrimary: onAccent,
    primaryContainer: Color(0xFF3B1E21),
    onPrimaryContainer: accent,
    secondary: accentAlt,
    onSecondary: onAccent,
    secondaryContainer: Color(0xFF17233F),
    onSecondaryContainer: Color(0xFFB7CCFF),
    tertiary: warning,
    onTertiary: onAccent,
    tertiaryContainer: Color(0xFF3A2A12),
    onTertiaryContainer: Color(0xFFFFD79A),
    error: error,
    onError: onAccent,
    errorContainer: errorContainer,
    onErrorContainer: onErrorContainer,
    surface: canvas,
    onSurface: ink,
    surfaceDim: canvas,
    surfaceBright: elevated,
    surfaceContainerLowest: canvas,
    surfaceContainerLow: card,
    surfaceContainer: card,
    surfaceContainerHigh: elevated,
    surfaceContainerHighest: elevated,
    onSurfaceVariant: inkMuted,
    outline: outline,
    outlineVariant: border,
    shadow: Color(0xFF000000),
    scrim: Color(0x99000000),
    inverseSurface: ink,
    onInverseSurface: canvas,
    inversePrimary: accent,
    surfaceTint: Colors.transparent,
  );
}
