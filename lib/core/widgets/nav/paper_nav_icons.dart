// GENERATED FILE - do not edit by hand.
// Source: tool/navicons/build_nav_icons.py  ->  python tool/navicons/build_nav_icons.py
//
// The navigation marks as const data. Each mark is a list of
// sub-paths in M/L/Z form inside a 24 x 24 box, painted by
// `PaperNavIcon` through `parsePathData` - no SVG package, and the
// geometry stays in one editable place.

/// Hand-cut navigation marks.
///
/// Drawn in the collage's language: monoline, never a perfect circle or
/// a perfect rectangle. The paths are data, so a mark can be recoloured,
/// scaled and animated by a `CustomPainter` at any size.
enum PaperNavMark {
  timer,
  tasks,
  reminders,
  reports,
  settings;

  /// Side of the square every path is drawn in.
  static const double viewBox = 24;

  /// Stroke weight of every mark, in [viewBox] units.
  static const double strokeWidth = 1.9;

  /// Sub-paths of the mark, in paint order.
  static const Map<PaperNavMark, List<String>> pathData =
      <PaperNavMark, List<String>>{
    PaperNavMark.timer: <String>[
      'M14.06 6.23L15.1 6.57L16.07 7.09L16.9 7.81L17.6 8.64L18.26 9.5L18.89 10.4L19.38 11.4L19.6 12.5L19.57 13.62L19.4 14.72L19.12 15.78L18.68 16.79L18.09 17.72L17.38 18.55L16.6 19.31L15.69 19.95L14.68 20.37L13.61 20.59L12.54 20.74L11.45 20.86L10.33 20.84L9.25 20.56L8.27 20.02L7.38 19.34L6.58 18.59L5.88 17.74L5.34 16.78L4.94 15.77L4.64 14.71L4.49 13.62L4.56 12.52L4.87 11.47L5.27 10.47L5.69 9.47L6.22 8.48L6.95 7.63L7.87 6.99L8.88 6.54L9.93 6.19',
      'M12 5.9L12.03 5L11.94 4.1L12 3.2',
      'M9.8 3.2L11.27 3.14L12.73 3.21L14.2 3.2',
      'M12 13.4L12.01 11.9L11.97 10.4L12 8.9',
      'M12 13.4L13.3 13.97L14.61 14.51L15.9 15.1',
    ],
    PaperNavMark.tasks: <String>[
      'M4.5 7.2L6.77 7.34L9.03 7.3L11.3 7.36L12.4 8.3L12.3 10.75L12.35 13.2L11.85 15.65L12.39 18.1L11.3 19.2L9.03 19.15L6.77 19.19L4.5 19.05L3.4 18.1L3.52 15.65L3.93 13.2L3.42 10.75L3.47 8.3Z',
      'M5.8 12.4L6.66 13.41L7.68 14.26L8.6 15.2L9.74 13.47L10.86 11.73L12.07 10.05L13.16 8.28L14.22 6.5L15.4 4.8',
      'M16.6 11.2L18 11.08L19.4 11.09L20.8 11',
      'M16.6 16.4L17.73 16.36L18.86 16.19L20 16.2',
    ],
    PaperNavMark.reminders: <String>[
      'M6.62 10.8L6.53 9.71L6.77 8.63L7.39 7.72L8.11 6.91L8.93 6.2L9.91 5.77L10.94 5.49L12 5.28L13.07 5.4L14.05 5.84L15.02 6.28L15.99 6.81L16.69 7.67L17.09 8.69L17.41 9.72L17.52 10.8',
      'M6.5 10.8L6.37 12.47L6.19 14.14L6 15.8',
      'M17.5 10.8L17.62 12.47L17.93 14.12L18 15.8',
      'M3.8 17.6L4.56 17.04L5.27 16.4L6 15.8',
      'M18 15.8L18.77 16.36L19.47 16.99L20.2 17.6',
      'M3.8 17.6L5.85 17.63L7.9 17.66L9.95 17.58L12 17.5L14.05 17.54L16.1 17.6L18.15 17.6L20.2 17.6',
      'M13.41 19.4L13.27 20.14L12.67 20.56L12 20.78L11.3 20.62L10.73 20.14L10.66 19.4L10.8 18.71L11.3 18.18L12 17.93L12.67 18.24L13.2 18.71L13.41 19.4',
      'M12 5.3L12.01 4.8L11.95 4.3L12 3.8',
    ],
    PaperNavMark.reports: <String>[
      'M3.4 19.4L5.31 19.39L7.22 19.33L9.13 19.29L11.04 19.33L12.96 19.39L14.87 19.35L16.78 19.25L18.69 19.2L20.6 19.2',
      'M6.6 19.2L6.63 17.13L6.56 15.07L6.6 13',
      'M12 19.2L11.97 17.17L11.96 15.14L12.03 13.11L12.02 11.09L11.95 9.06L11.99 7.03L12 5',
      'M17.4 19.2L17.39 17.36L17.4 15.52L17.44 13.68L17.41 11.84L17.4 10',
    ],
    PaperNavMark.settings: <String>[
      'M3.6 5.6L5.7 5.61L7.8 5.61L9.9 5.58L12 5.5L14.1 5.51L16.2 5.61L18.3 5.63L20.4 5.6',
      'M3.6 12L5.7 12.02L7.8 12.05L9.9 12.04L12 11.98L14.1 11.95L16.2 12L18.3 12.02L20.4 12',
      'M3.6 18.4L5.7 18.44L7.8 18.39L9.9 18.35L12 18.37L14.1 18.38L16.2 18.37L18.3 18.39L20.4 18.4',
      'M7.3 3.4L8.03 3.87L8.77 3.81L9.5 3.51L10.6 4.5L10.53 5.23L10.2 5.97L10.48 6.7L9.5 7.8L8.77 7.69L8.03 7.78L7.3 7.69L6.2 6.7L6.21 5.97L6.27 5.23L6.28 4.5Z',
      'M14.3 9.8L15.03 9.87L15.77 10.17L16.5 10.08L17.6 10.9L17.58 11.63L17.5 12.37L17.15 13.1L16.5 14.2L15.77 13.7L15.03 14.17L14.3 14.1L13.2 13.1L13.59 12.37L13.33 11.63L13.24 10.9Z',
      'M9.9 16.2L10.63 16.26L11.37 16.25L12.1 16.25L13.2 17.3L12.8 18.03L12.89 18.77L13.06 19.5L12.1 20.6L11.37 20.52L10.63 20.47L9.9 20.57L8.8 19.5L8.85 18.77L8.8 18.03L8.9 17.3Z',
    ],
  };

  /// Sub-paths of this mark, ready for `parsePathData`.
  List<String> get paths => pathData[this]!;
}
