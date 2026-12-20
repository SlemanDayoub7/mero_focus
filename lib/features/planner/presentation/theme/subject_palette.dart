import 'dart:ui';

/// Stable color choices for subjects, stored as ARGB hex strings.
///
/// Every entry is a named token so widgets never construct ad-hoc colors. The
/// swatches act as surfaces (strips and dots) on the dark canvas, so they are
/// vibrant rather than deep: each one stays clearly visible on #0F0F11 and
/// keeps its identity next to the single app accent.
abstract final class SubjectPalette {
  /// Bright sky blue.
  static const Color skyBlue = Color(0xFF4DA3FF);

  /// Indigo blue, close to the fixed secondary accent.
  static const Color royalBlue = Color(0xFF6185EF);

  /// Warm amber.
  static const Color amber = Color(0xFFF6AA28);

  /// Fresh teal.
  static const Color teal = Color(0xFF2DD4BF);

  /// Soft violet.
  static const Color purple = Color(0xFFA78BFA);

  /// Rose red, distinct from the primary accent.
  static const Color rose = Color(0xFFF14B74);

  /// Fresh green.
  static const Color green = Color(0xFF4ADE80);

  /// Warm copper.
  static const Color copper = Color(0xFFE77840);

  /// All selectable subject colors, in the order shown in the editor.
  static const List<Color> colors = <Color>[
    skyBlue,
    royalBlue,
    amber,
    teal,
    purple,
    rose,
    green,
    copper,
  ];

  static String toHex(Color color) =>
      color.toARGB32().toRadixString(16).padLeft(8, '0');

  static Color fromHex(String hex) =>
      Color(int.parse(hex.replaceFirst('#', ''), radix: 16));
}
