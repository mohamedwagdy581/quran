import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/core/settings/app_settings_cubit.dart';
import 'package:quran/core/settings/app_settings_state.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/features/translation/domain/translation.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<PrefsStorage> _storage([Map<String, Object> values = const {}]) {
  SharedPreferences.setMockInitialValues(values);
  return PrefsStorage.create();
}

void main() {
  test('starts with defaults when nothing is saved', () async {
    final cubit = AppSettingsCubit(await _storage());
    expect(cubit.state, AppSettingsState.initial);
  });

  test('loads saved values and clamps a bad font size', () async {
    final cubit = AppSettingsCubit(await _storage({
      'settings.theme_mode': 'dark',
      'settings.reading_mode': 'mushaf',
      'settings.quran_font_size': 90.0,
    }));
    expect(cubit.state.themeMode, ThemeMode.dark);
    expect(cubit.state.readingMode, ReadingMode.mushaf);
    expect(cubit.state.quranFontSize, AppSettingsState.maxFontSize);
  });

  test('persists changes so a new cubit reads them back', () async {
    final storage = await _storage();
    final cubit = AppSettingsCubit(storage);
    await cubit.setThemeMode(ThemeMode.light);
    await cubit.setQuranFontSize(34);
    await cubit.setReadingMode(ReadingMode.mushaf);

    final reloaded = AppSettingsCubit(storage).state;
    expect(reloaded.themeMode, ThemeMode.light);
    expect(reloaded.quranFontSize, 34);
    expect(reloaded.readingMode, ReadingMode.mushaf);
  });

  test('resetQuranFont goes back to the default size', () async {
    final cubit = AppSettingsCubit(await _storage({'settings.quran_font_size': 40.0}));
    await cubit.resetQuranFont();
    expect(cubit.state.quranFontSize, AppSettingsState.defaultFontSize);
  });

  test('mushaf style defaults to warif, persists, and ignores unknown names', () async {
    final storage = await _storage();
    final cubit = AppSettingsCubit(storage);
    expect(cubit.state.mushafStyle, MushafStyle.warif);
    await cubit.setMushafStyle(MushafStyle.ornamented);
    expect(AppSettingsCubit(storage).state.mushafStyle, MushafStyle.ornamented);

    final unknown = AppSettingsCubit(await _storage({'settings.mushaf_style': 'nope'}));
    expect(unknown.state.mushafStyle, MushafStyle.warif);
  });

  test('the date is Hijri by default and the choice persists', () async {
    final storage = await _storage();
    final cubit = AppSettingsCubit(storage);
    expect(cubit.state.gregorianDate, isFalse);
    await cubit.setGregorianDate(true);
    expect(AppSettingsCubit(storage).state.gregorianDate, isTrue);
  });

  test('translation is off by default, persists, and can be turned off again', () async {
    final storage = await _storage();
    final cubit = AppSettingsCubit(storage);
    expect(cubit.state.translation, isNull);
    await cubit.setTranslation(Translation.french);
    await cubit.setQuranFontSize(30);
    expect(cubit.state.translation, Translation.french);
    expect(AppSettingsCubit(storage).state.translation, Translation.french);
    await cubit.setTranslation(null);
    expect(cubit.state.translation, isNull);
    expect(AppSettingsCubit(storage).state.translation, isNull);
  });

  test('a new user starts with the plain mushaf pages; a saved choice stays', () async {
    SharedPreferences.setMockInitialValues({});
    final fresh = AppSettingsCubit(await PrefsStorage.create()).state;
    expect(fresh.readingMode, ReadingMode.mushaf);
    expect(fresh.mushafStyle, MushafStyle.warif);

    SharedPreferences.setMockInitialValues({'settings.reading_mode': 'verses'});
    expect(AppSettingsCubit(await PrefsStorage.create()).state.readingMode, ReadingMode.verses);
  });
}
