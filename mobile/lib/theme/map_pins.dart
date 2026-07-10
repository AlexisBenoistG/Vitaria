import 'dart:math';

/// Deterministic pseudo-position for the decorative search map — not real
/// geocoding, just a stable radial layout per activity (further activities
/// sit further from the "you are here" center), mirroring the prototype.
class PinPosition {
  final double leftPct;
  final double topPct;
  const PinPosition(this.leftPct, this.topPct);
}

PinPosition pinPositionFor(String activityId, double distanceKm) {
  final angleDeg = (activityId.hashCode.abs() * 63) % 360;
  final angleRad = angleDeg * pi / 180;
  final radiusPct = min(42.0, 10 + distanceKm * 6.5);
  return PinPosition(
    50 + cos(angleRad) * radiusPct,
    50 + sin(angleRad) * radiusPct,
  );
}
