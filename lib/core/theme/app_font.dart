/// User-selectable UI fonts.
///
/// Every font is declared in `pubspec.yaml` and ships with the app, so the
/// Settings chooser can switch between them at runtime without a network
/// fetch. `labelKey` points at the localized name shown in the chooser.
enum AppFont {
  cairo(id: 'cairo', labelKey: 'fontCairo', family: 'Cairo'),
  caveat(id: 'caveat', labelKey: 'fontCaveat', family: 'Caveat'),
  arefRuqaa(id: 'aref_ruqaa', labelKey: 'fontArefRuqaa', family: 'ArefRuqaa'),
  patrickHand(
    id: 'patrick_hand',
    labelKey: 'fontPatrickHand',
    family: 'PatrickHand',
  );

  const AppFont({
    required this.id,
    required this.labelKey,
    required this.family,
  });

  /// Stable id used for persistence.
  final String id;

  /// ARB key of the name shown in the Settings chooser.
  final String labelKey;

  /// The `fontFamily` value applied to the app theme.
  final String family;

  /// The original brand font; used when no preference has been saved.
  static const AppFont defaultFont = cairo;

  static AppFont fromId(String? id) {
    for (final font in AppFont.values) {
      if (font.id == id) return font;
    }
    return AppFont.defaultFont;
  }
}
