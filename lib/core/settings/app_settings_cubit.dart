import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../storage/prefs_storage.dart';
import 'app_settings_state.dart';

/// App-wide preferences. Provided once in `MyApp` and read by any feature.
class AppSettingsCubit extends Cubit<AppSettingsState> {
  AppSettingsCubit(this._storage) : super(AppSettingsState.initial) {
    _load();
  }

  final PrefsStorage _storage;

  static const _kThemeMode = 'settings.theme_mode';
  static const _kFontSize = 'settings.quran_font_size';
  static const _kReadingMode = 'settings.reading_mode';
  static const _kMushafStyle = 'settings.mushaf_style';

  void _load() {
    final theme = ThemeMode.values.asNameMap()[_storage.getString(_kThemeMode)];
    final mode = ReadingMode.values.asNameMap()[_storage.getString(_kReadingMode)];
    final size = _storage.getDouble(_kFontSize);
    emit(state.copyWith(
      themeMode: theme,
      readingMode: mode,
      mushafStyle: MushafStyle.values.asNameMap()[_storage.getString(_kMushafStyle)],
      quranFontSize: size?.clamp(
        AppSettingsState.minFontSize,
        AppSettingsState.maxFontSize,
      ),
    ));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(state.copyWith(themeMode: mode));
    await _storage.setString(_kThemeMode, mode.name);
  }

  Future<void> setQuranFontSize(double size) async {
    emit(state.copyWith(quranFontSize: size));
    await _storage.setDouble(_kFontSize, size);
  }

  Future<void> setReadingMode(ReadingMode mode) async {
    emit(state.copyWith(readingMode: mode));
    await _storage.setString(_kReadingMode, mode.name);
  }

  Future<void> setMushafStyle(MushafStyle style) async {
    emit(state.copyWith(mushafStyle: style));
    await _storage.setString(_kMushafStyle, style.name);
  }

  Future<void> resetQuranFont() => setQuranFontSize(AppSettingsState.defaultFontSize);
}
