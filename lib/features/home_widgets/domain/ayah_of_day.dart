import '../../quran/domain/models/ayah_ref.dart';

/// Short, self-contained ayahs that read well on their own, one per day.
///
/// Every reference was checked against the bundled Mushaf text.
abstract final class AyahOfDay {
  static const refs = [
    AyahRef(1, 5), AyahRef(2, 45), AyahRef(2, 152), AyahRef(2, 153), AyahRef(2, 156), //
    AyahRef(2, 186), AyahRef(2, 201), AyahRef(3, 8), AyahRef(3, 31), AyahRef(3, 139),
    AyahRef(3, 200), AyahRef(4, 28), AyahRef(6, 162), AyahRef(7, 23), AyahRef(7, 56),
    AyahRef(8, 46), AyahRef(9, 51), AyahRef(12, 87), AyahRef(13, 28), AyahRef(14, 7),
    AyahRef(15, 49), AyahRef(16, 97), AyahRef(17, 24), AyahRef(17, 80), AyahRef(18, 10),
    AyahRef(20, 25), AyahRef(20, 46), AyahRef(21, 87), AyahRef(23, 118), AyahRef(25, 74),
    AyahRef(26, 80), AyahRef(27, 62), AyahRef(28, 24), AyahRef(29, 69), AyahRef(30, 21),
    AyahRef(33, 41), AyahRef(33, 56), AyahRef(35, 15), AyahRef(39, 53), AyahRef(40, 44),
    AyahRef(40, 60), AyahRef(42, 19), AyahRef(50, 16), AyahRef(51, 56), AyahRef(55, 13),
    AyahRef(64, 16), AyahRef(65, 3), AyahRef(71, 10), AyahRef(93, 5), AyahRef(94, 5),
    AyahRef(94, 6), AyahRef(112, 1),
  ];

  /// Same ayah all day, a different one tomorrow. Steps through [refs] by a
  /// stride coprime to its length, so consecutive days jump around the
  /// Mushaf yet every ayah comes up once per cycle.
  static AyahRef forDate(DateTime day) {
    final n = DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
    return refs[(n * stride) % refs.length];
  }

  static const stride = 23;
}
