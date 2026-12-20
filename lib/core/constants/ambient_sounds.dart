/// Ids stored in preferences for the bundled ambience loops.
abstract final class AmbientSounds {
  /// Ambience is paused for the current release. Flip this to bring the
  /// soundscape, its Settings picker and its bundled loops back.
  static bool get enabled => false;

  static const String white = 'white_noise';
  static const String pink = 'pink_noise';
  static const String brown = 'brown_noise';
  static const String rain = 'rain';
  static const String sea = 'sea';
  static const String forest = 'forest';
  static const String birds = 'birds';
  static const String cafe = 'cafe';

  static const List<String> all = <String>[
    white,
    pink,
    brown,
    rain,
    sea,
    forest,
    birds,
    cafe,
  ];

  /// Asset path relative to `assets/` (audioplayers' AssetSource root).
  static String? assetFor(String id) {
    return switch (id) {
      white => 'sounds/white_noise.mp3',
      pink => 'sounds/pink_noise.mp3',
      brown => 'sounds/brown_noise.mp3',
      rain => 'sounds/rain.mp3',
      sea => 'sounds/sea.mp3',
      forest => 'sounds/forest.mp3',
      birds => 'sounds/birds.mp3',
      cafe => 'sounds/cafe.mp3',
      _ => null,
    };
  }

  static const String endChimeAsset = 'sounds/timer_end.wav';
}
