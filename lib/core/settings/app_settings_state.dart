import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

enum ReadingMode { verses, mushaf }

class AppSettingsState extends Equatable {
  const AppSettingsState({
    required this.themeMode,
    required this.quranFontSize,
    required this.readingMode,
  });

  static const minFontSize = 20.0;
  static const maxFontSize = 44.0;
  static const defaultFontSize = 28.0;

  static const initial = AppSettingsState(
    themeMode: ThemeMode.system,
    quranFontSize: defaultFontSize,
    readingMode: ReadingMode.verses,
  );

  final ThemeMode themeMode;

  /// Font size of the Quran text in both reading modes.
  final double quranFontSize;

  /// Last reading mode the user picked in the reader.
  final ReadingMode readingMode;

  AppSettingsState copyWith({
    ThemeMode? themeMode,
    double? quranFontSize,
    ReadingMode? readingMode,
  }) {
    return AppSettingsState(
      themeMode: themeMode ?? this.themeMode,
      quranFontSize: quranFontSize ?? this.quranFontSize,
      readingMode: readingMode ?? this.readingMode,
    );
  }

  @override
  List<Object?> get props => [themeMode, quranFontSize, readingMode];
}
