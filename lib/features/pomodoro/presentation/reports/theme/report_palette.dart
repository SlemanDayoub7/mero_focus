import 'package:flutter/material.dart';

/// Colors for the reports screen, taken from the app's theme so they follow
/// the accent color the user picked (primary / secondary / on* roles) instead
/// of a hard-coded red. Only status colors (success, warning) stay fixed.
/// Colors for the reports screen. Everything here is SOLID (no transparency,
/// no glass): the surfaces are layered steps computed from the theme's own
/// `surface` and `onSurface`, so the contrast between background, card,
/// raised card and border is always clear, whatever the app theme does with
/// opacity. The accent follows the user's chosen primary color.
class ReportPalette {
  const ReportPalette._(this._scheme);

  factory ReportPalette.of(BuildContext context) =>
      ReportPalette._(Theme.of(context).colorScheme);

  final ColorScheme _scheme;

  // Share of `onSurface` mixed into `surface` for each layer. On a dark theme
  // these give steps like the original palette (0F0F11 -> 1B1B1E -> 262629).
  static const double _cardStep = 0.05;
  static const double _raisedStep = 0.095;
  static const double _borderStep = 0.15;

  /// Opaque version of the theme surface (a translucent surface becomes solid).
  Color get bg => _scheme.surface.withValues(alpha: 1);

  Color _layer(double step) => Color.alphaBlend(
    _scheme.onSurface.withValues(alpha: step),
    bg,
  );

  /// Cards, then raised things on cards (chips, tiles, bar tracks), then borders.
  Color get card => _layer(_cardStep);
  Color get cardElevated => _layer(_raisedStep);
  Color get border => _layer(_borderStep);

  /// The user's accent color and what to draw on top of it.
  Color get accent => _scheme.primary.withValues(alpha: 1);
  Color get onAccent => _scheme.onPrimary.withValues(alpha: 1);

  /// Second series color (comparisons, secondary charts).
  Color get accentAlt => _scheme.secondary.withValues(alpha: 1);

  Color get text => _scheme.onSurface.withValues(alpha: 1);
  Color get textMuted => _scheme.onSurfaceVariant.withValues(alpha: 1);
  Color get danger => _scheme.error.withValues(alpha: 1);

  // Status colors keep their meaning regardless of the accent.
  Color get success => const Color(0xFF3BDB9A);
  Color get warning => const Color(0xFFFFC24B);

  /// A soft version of [color] as a SOLID color: [color] mixed into the card
  /// surface by [strength] (0..1). Use it instead of `withOpacity` for tinted
  /// backgrounds, selected chips, dimmed bars, etc.
  Color tint(Color color, double strength) => Color.alphaBlend(
    color.withValues(alpha: strength.clamp(0.0, 1.0)),
    card,
  );

  /// Palette for category charts: theme colors first, then fixed extras.
  List<Color> get chart => [
    accent,
    accentAlt,
    _scheme.tertiary.withValues(alpha: 1),
    success,
    warning,
    const Color(0xFFB07BFF),
    const Color(0xFFFF8F6B),
    const Color(0xFF4BD0FF),
  ];
}

extension ReportThemeContext on BuildContext {
  /// `context.rc.accent`, `context.rc.text`, `context.rc.tint(color, .2)`, ...
  ReportPalette get rc => ReportPalette.of(this);
}