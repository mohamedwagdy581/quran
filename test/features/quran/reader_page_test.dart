import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/core/di/app_di.dart';
import 'package:quran/core/settings/app_settings_cubit.dart';
import 'package:quran/core/settings/app_settings_state.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/core/ui/app_text.dart';
import 'package:quran/features/hifz/data/hifz_repo.dart';
import 'package:quran/features/quran/data/datasources/quran_local_source.dart';
import 'package:quran/features/quran/data/repos/quran_repo_impl.dart';
import 'package:quran/features/quran/data/repos/reading_progress_repo_impl.dart';
import 'package:quran/features/quran/view/pages/reader_page.dart';
import 'package:quran/features/quran/view/widgets/mushaf_page.dart';
import 'package:quran/features/recitation/data/repos/recitation_repo_impl.dart';
import 'package:quran/features/recitation/view/cubit/recitation_cubit.dart';
import 'package:quran/features/recitation/view/widgets/player_bar.dart';
import 'package:quran/features/translation/data/translation_repo_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../recitation/recitation_test.dart' show FakePlayer;

void main() {
  testWidgets('a mushaf page stays clear of the system bar and of the player', (t) async {
    const screen = Size(390, 844);
    const systemBar = 48.0;
    t.view
      ..physicalSize = screen
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(bottom: systemBar)
      ..viewPadding = const FakeViewPadding(bottom: systemBar);
    addTearDown(t.view.reset);

    late AppSettingsCubit settings;
    late RecitationCubit recitation;
    await t.runAsync(() async {
      await (FontLoader(AppText.quranFont)..addFont(rootBundle.load('assets/fonts/HafsSmart_08.ttf'))).load();
      SharedPreferences.setMockInitialValues({});
      final storage = await PrefsStorage.create();
      AppDI.quranRepo = QuranRepoImpl(QuranLocalSource());
      AppDI.readingRepo = ReadingProgressRepoImpl(storage);
      AppDI.hifzRepo = HifzRepo(storage);
      AppDI.translationRepo = TranslationRepoImpl(rootDir: () => throw UnimplementedError());
      await AppDI.quranRepo.getSurahs();
      settings = AppSettingsCubit(storage);
      await settings.setReadingMode(ReadingMode.mushaf);
      await settings.setMushafStyle(MushafStyle.ornamented);
      recitation = RecitationCubit(
        RecitationRepoImpl(storage, rootDir: () => throw UnimplementedError()),
        AppDI.quranRepo,
        FakePlayer(),
      );
    });
    addTearDown(recitation.close);

    await t.pumpWidget(MultiBlocProvider(
      providers: [BlocProvider.value(value: settings), BlocProvider.value(value: recitation)],
      child: MaterialApp(
        builder: (_, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
        home: const ReaderPage.atPage(287),
      ),
    ));
    for (var i = 0; i < 10; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await t.pump();
    }

    final pageNumber = find.text('٢٨٧');
    double hidden() => t
        .state<ScrollableState>(find.descendant(of: find.byType(MushafPage), matching: find.byType(Scrollable)))
        .position
        .maxScrollExtent;
    for (final style in MushafStyle.values) {
      await t.runAsync(() => settings.setMushafStyle(style));
      await t.pump();
      expect(t.getRect(pageNumber).bottom, lessThanOrEqualTo(screen.height - systemBar), reason: style.name);
      expect(hidden(), 0, reason: style.name);
    }

    await t.runAsync(() => recitation.playSurah(17, fromAyah: 50));
    await t.pump();
    await t.pump();
    final player = t.getRect(find.byType(PlayerBar));
    expect(player.height, greaterThan(systemBar));
    expect(t.getRect(pageNumber).bottom, lessThanOrEqualTo(player.top));
    // No gap left for the system bar twice, and the text fits the new height.
    expect(player.top - t.getRect(pageNumber).bottom, lessThan(systemBar / 2));
    expect(hidden(), 0);
    expect(t.takeException(), isNull);

    await t.pumpWidget(const SizedBox());
  });
}
