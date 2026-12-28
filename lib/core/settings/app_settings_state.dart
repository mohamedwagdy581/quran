import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/translation/domain/translation.dart';

enum ReadingMode { verses, mushaf }

/// Look of a page in mushaf mode.
enum MushafStyle {
  warif,
  ornamented,
  tajweed;

  /// The page sits in the ornamented frame.
  bool get framed => this != warif;
}

class AppSettingsState extends Equatable {
  const AppSettingsState({
    required this.themeMode,
    required this.quranFontSize,
    required this.readingMode,
    required this.mushafStyle,
    this.translation,
    this.gregorianDate = false,
    this.mushafZoom = 1,
    this.boldMushaf = true,
    this.keepAwake = true,
    this.guideSeen = false,
  });

  static const minFontSize = 20.0;
  static const maxFontSize = 44.0;
  static const defaultFontSize = 28.0;

  /// Steps of [mushafZoom]; 1 is the page as printed.
  static const maxMushafZoom = 2.2, mushafZoomStep = .2;

  static const initial = AppSettingsState(
    themeMode: ThemeMode.system,
    quranFontSize: defaultFontSize,
    readingMode: ReadingMode.mushaf,
    mushafStyle: MushafStyle.warif,
  );

  final ThemeMode themeMode;

  /// Font size of the Quran text in verses mode, and of the azkar.
  final double quranFontSize;

  /// Last reading mode the user picked in the reader.
  final ReadingMode readingMode;

  /// Page look in mushaf mode.
  final MushafStyle mushafStyle;

  /// Shown under each ayah in verses mode; null when translations are off.
  final Translation? translation;

  /// The prayer card shows the Gregorian date instead of the Hijri one.
  final bool gregorianDate;

  /// How much larger than the printed page the text of mushaf mode is. At 1
  /// the page keeps the print's own lines.
  final double mushafZoom;

  /// Heavier letters in mushaf mode.
  final bool boldMushaf;

  /// The screen stays on while the reader is open.
  final bool keepAwake;

  /// The user opened or closed the invitation to the app's guide.
  final bool guideSeen;

  AppSettingsState copyWith({
    ThemeMode? themeMode,
    double? quranFontSize,
    ReadingMode? readingMode,
    MushafStyle? mushafStyle,
    Translation? Function()? translation,
    bool? gregorianDate,
    double? mushafZoom,
    bool? boldMushaf,
    bool? keepAwake,
    bool? guideSeen,
  }) {
    return AppSettingsState(
      themeMode: themeMode ?? this.themeMode,
      quranFontSize: quranFontSize ?? this.quranFontSize,
      readingMode: readingMode ?? this.readingMode,
      mushafStyle: mushafStyle ?? this.mushafStyle,
      translation: translation == null ? this.translation : translation(),
      gregorianDate: gregorianDate ?? this.gregorianDate,
      mushafZoom: mushafZoom ?? this.mushafZoom,
      boldMushaf: boldMushaf ?? this.boldMushaf,
      keepAwake: keepAwake ?? this.keepAwake,
      guideSeen: guideSeen ?? this.guideSeen,
    );
  }

  @override
  List<Object?> get props => [
        themeMode, quranFontSize, readingMode, mushafStyle, translation, gregorianDate, mushafZoom, boldMushaf, //
        keepAwake, guideSeen,
      ];
}
