import 'package:flutter/material.dart';

import 'app_colors.dart';

/// User-selectable accent colours.
///
/// Every accent is vibrant enough to stand out on the dark canvas while still
/// carrying [AppColors.onAccent] (near-black) for labels, so buttons stay
/// readable without pure white. The secondary blue is fixed and never part of
/// this list: it belongs to charts and data series only.
enum AppAccent {
  royal(id: 'royal', labelKey: 'accentRoyal', color: Color(0xFF6185EF)),
  violet(id: 'violet', labelKey: 'accentViolet', color: Color(0xFFA78BFA)),
  crimson(id: 'crimson', labelKey: 'accentCrimson', color: Color(0xFFFF4B4B)),
  amber(id: 'amber', labelKey: 'accentAmber', color: Color(0xFFF6AA28)),
  emerald(id: 'emerald', labelKey: 'accentEmerald', color: Color(0xFF34D399)),
  magenta(id: 'magenta', labelKey: 'accentMagenta', color: Color(0xFFEF48B7)),
  indigo(id: 'indigo', labelKey: 'accentIndigo', color: Color(0xFF8B8AF5)),
  olive(id: 'olive', labelKey: 'accentOlive', color: Color(0xFFA8CE3A)),
  teal(id: 'teal', labelKey: 'accentTeal', color: Color(0xFF2DD4BF)),
  cyan(id: 'cyan', labelKey: 'accentCyan', color: Color(0xFF22D3EE)),
  orange(id: 'orange', labelKey: 'accentOrange', color: Color(0xFFFB8C3A)),
  rose(id: 'rose', labelKey: 'accentRose', color: Color(0xFFF14B74)),
  grass(id: 'grass', labelKey: 'accentGrass', color: Color(0xFF6EDB3C)),
  plum(id: 'plum', labelKey: 'accentPlum', color: Color(0xFFD44EE9)),
  slate(id: 'slate', labelKey: 'accentSlate', color: Color(0xFF86A3CB)),
  copper(id: 'copper', labelKey: 'accentCopper', color: Color(0xFFE77840)),
  peach(id: 'peach', labelKey: 'accentPeach', color: Color(0xFFFF9E8D));

  const AppAccent({
    required this.id,
    required this.labelKey,
    required this.color,
  });

  /// Stable id used for persistence.
  final String id;

  /// ARB key of the name shown in the Settings chooser.
  final String labelKey;

  /// The single accent colour, used as `primary`.
  final Color color;

  /// The brand accent. It is the same salmon as the collage paper, so a fresh
  /// install is already wearing the identity; the chooser only ever changes
  /// the chrome, never the printed paper.
  static const AppAccent defaultAccent = peach;

  static AppAccent fromId(String? id) {
    for (final accent in AppAccent.values) {
      if (accent.id == id) return accent;
    }
    return AppAccent.defaultAccent;
  }

  /// Overrides only the primary roles. Surfaces and ink come from
  /// [AppColors.dark] and stay identical for every accent.
  ColorScheme schemeFor() {
    return AppColors.dark.copyWith(
      primary: color,
      onPrimary: AppColors.onAccent,
      primaryContainer: AppColors.tint(color, 0.08),
      onPrimaryContainer: color,
      inversePrimary: color,
      surfaceTint: Colors.transparent,
    );
  }
}
