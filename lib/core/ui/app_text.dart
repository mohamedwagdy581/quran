import 'package:material_ui/material_ui.dart';

/// Font families declared in pubspec.yaml.
abstract final class AppText {
  /// King Fahd Complex "Hafs Smart" font. The Quran text in
  /// `assets/data/quran_hafs.json` is encoded for this font only.
  static const quranFont = 'HafsSmart';

  /// Makes the Quran text a little heavier. The font has one weight, and the
  /// system's own bold is too thick for its small marks, so the same letters
  /// are drawn again a hair to each side. [color] must be that of the text.
  static List<Shadow> heavier(Color color) =>
      [Shadow(color: color, offset: const Offset(.4, 0)), Shadow(color: color, offset: const Offset(-.4, 0))];

  /// Standard Unicode Quranic font, for any non-Hafs-encoded Arabic text
  /// (basmala, verses quoted in azkar).
  static const uthmaniFont = 'MeQuran';
}
