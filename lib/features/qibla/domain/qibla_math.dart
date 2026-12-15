/// Pure angle helpers for the qibla compass.
abstract final class QiblaMath {
  /// Facing the qibla within ± this many degrees counts as aligned.
  static const alignTolerance = 5.0;

  /// Accuracy (± degrees) worse than this asks the user to calibrate.
  static const poorAccuracy = 30.0;

  /// Any angle -> [0, 360).
  static double normalize(double deg) {
    final r = deg % 360;
    return r < 0 ? r + 360 : r;
  }

  /// Signed angle from [heading] to [qibla] in (-180, 180].
  /// Positive = turn clockwise (right).
  static double relative(double qibla, double heading) {
    final r = normalize(qibla - heading);
    return r > 180 ? r - 360 : r;
  }

  static bool isAligned(double qibla, double heading) => relative(qibla, heading).abs() <= alignTolerance;

  static bool isPoorAccuracy(double? accuracy) => accuracy != null && accuracy > poorAccuracy;

  /// Returns the angle equal to [next] (mod 360) that is closest to [previous],
  /// so an animated rotation takes the short way (359° -> 1° is +2°, not -358°).
  static double unwrap(double previous, double next) {
    final delta = relative(next, previous);
    return previous + delta;
  }

  static const _cardinals = [
    'الشمال',
    'الشمال الشرقي',
    'الشرق',
    'الجنوب الشرقي',
    'الجنوب',
    'الجنوب الغربي',
    'الغرب',
    'الشمال الغربي',
  ];

  /// Nearest of 8 compass directions, in Arabic (e.g. 136° -> الجنوب الشرقي).
  static String cardinal(double deg) => _cardinals[(normalize(deg) / 45).round() % 8];
}
