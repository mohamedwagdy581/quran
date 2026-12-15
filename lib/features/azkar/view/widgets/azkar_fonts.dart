import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_text.dart';

/// Text styles of azkar content, scaled from the user's Quran font size.
abstract final class AzkarFonts {
  static const _zikrScale = 0.72;

  static TextStyle zikr(double quranFontSize) => TextStyle(
    fontFamily: AppText.uthmaniFont,
    fontSize: quranFontSize * _zikrScale,
    height: 1.9,
  );

  /// For `aya_text` of quran_hafs.json, which renders only with HafsSmart.
  static TextStyle quran(double quranFontSize) => TextStyle(
    fontFamily: AppText.quranFont,
    fontSize: quranFontSize * 0.85,
    height: 2,
  );
}
