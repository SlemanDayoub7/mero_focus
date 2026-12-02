import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Features that can be gated behind a subscription later.
enum ProFeature {
  streaks,
  insights,
  peakHours,
  achievements,
  sessionHistory,
  yearReview,
}

/// Which [ProFeature]s the user can use.
///
/// Everything is unlocked today. To start charging, replace the provider body
/// with the real purchase state, e.g. `Entitlements({ProFeature.sessionHistory})`
/// for a free tier. No screen needs to change.
class Entitlements {
  const Entitlements.all() : _unlocked = null;
  const Entitlements(Set<ProFeature> unlocked) : _unlocked = unlocked;

  final Set<ProFeature>? _unlocked;

  bool has(ProFeature feature) {
    final unlocked = _unlocked;
    return unlocked == null || unlocked.contains(feature);
  }
}

final entitlementsProvider = Provider<Entitlements>(
  (ref) => const Entitlements.all(),
);
