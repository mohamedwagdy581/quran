import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/translation/domain/translation.dart';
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
  static const _kTranslation = 'settings.translation';
  static const _kGregorianDate = 'settings.gregorian_date';

  static const _kMushafZoom = 'settings.mushaf_zoom';
  static const _kBoldMushaf = 'settings.bold_mushaf';
  static const _kKeepAwake = 'settings.keep_awake';
  static const _kGuideSeen = 'settings.guide_seen';

  void _load() {
    final theme = ThemeMode.values.asNameMap()[_storage.getString(_kThemeMode)];
    final mode = ReadingMode.values.asNameMap()[_storage.getString(_kReadingMode)];
    final size = _storage.getDouble(_kFontSize);
    emit(state.copyWith(
      themeMode: theme,
      readingMode: mode,
      mushafStyle: MushafStyle.values.asNameMap()[_storage.getString(_kMushafStyle)],
      translation: () => Translation.values.asNameMap()[_storage.getString(_kTranslation)],
      gregorianDate: _storage.getBool(_kGregorianDate),
      mushafZoom: _storage.getDouble(_kMushafZoom)?.clamp(1, AppSettingsState.maxMushafZoom),
      boldMushaf: _storage.getBool(_kBoldMushaf),
      keepAwake: _storage.getBool(_kKeepAwake),
      guideSeen: _storage.getBool(_kGuideSeen),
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

  /// Null turns translations off.
  Future<void> setTranslation(Translation? translation) async {
    emit(state.copyWith(translation: () => translation));
    translation == null
        ? await _storage.remove(_kTranslation)
        : await _storage.setString(_kTranslation, translation.name);
  }

  Future<void> setGregorianDate(bool on) async {
    emit(state.copyWith(gregorianDate: on));
    await _storage.setBool(_kGregorianDate, on);
  }

  Future<void> setMushafZoom(double zoom) async {
    // Whole steps, so going back down always ends at the printed page.
    const step = AppSettingsState.mushafZoomStep;
    final snapped = 1 + ((zoom - 1) / step).round() * step;
    final value = snapped.clamp(1.0, AppSettingsState.maxMushafZoom);
    emit(state.copyWith(mushafZoom: value));
    await _storage.setDouble(_kMushafZoom, value);
  }

  Future<void> setBoldMushaf(bool on) async {
    emit(state.copyWith(boldMushaf: on));
    await _storage.setBool(_kBoldMushaf, on);
  }

  Future<void> setKeepAwake(bool on) async {
    emit(state.copyWith(keepAwake: on));
    await _storage.setBool(_kKeepAwake, on);
  }

  Future<void> markGuideSeen() async {
    emit(state.copyWith(guideSeen: true));
    await _storage.setBool(_kGuideSeen, true);
  }

  Future<void> resetQuranFont() => setQuranFontSize(AppSettingsState.defaultFontSize);
}
