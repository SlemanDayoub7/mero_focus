import 'package:flutter/material.dart';

import '../../../../core/constants/ambient_sounds.dart';
import '../../../../core/l10n/l10n_context.dart';

/// Localized name of the ambience loop stored in preferences.
String soundLabel(BuildContext context, String? id) {
  final l10n = context.l10n;
  return switch (id) {
    null => l10n.soundNone,
    AmbientSounds.white => l10n.soundWhite,
    AmbientSounds.pink => l10n.soundPink,
    AmbientSounds.brown => l10n.soundBrown,
    AmbientSounds.rain => l10n.soundRain,
    AmbientSounds.sea => l10n.soundSea,
    AmbientSounds.forest => l10n.soundForest,
    AmbientSounds.birds => l10n.soundBirds,
    AmbientSounds.cafe => l10n.soundCafe,
    _ => id,
  };
}
