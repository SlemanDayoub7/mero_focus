/// Change between two comparable numbers (e.g. this week vs last week).
class PeriodDelta {
  const PeriodDelta(this.current, this.previous);

  final num current;
  final num previous;

  /// Signed whole percent, or null when there is no baseline to compare to.
  int? get percent {
    if (previous <= 0) return null;
    return (((current - previous) / previous) * 100).round();
  }
}
