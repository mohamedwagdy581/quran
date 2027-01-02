import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/core/di/app_di.dart';
import 'package:quran/core/settings/app_settings_cubit.dart';
import 'package:quran/core/settings/app_settings_state.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/core/ui/app_text.dart';
import 'package:quran/core/utils/arabic_text.dart';
import 'package:quran/features/hifz/data/hifz_repo.dart';
import 'package:quran/features/quran/data/datasources/quran_local_source.dart';
import 'package:quran/features/quran/data/repos/quran_repo_impl.dart';
import 'package:quran/features/quran/data/repos/reading_progress_repo_impl.dart';
import 'package:quran/features/quran/domain/models/ayah_ref.dart';
import 'package:quran/features/quran/domain/models/juz.dart';
import 'package:quran/features/quran/view/pages/reader_page.dart';
import 'package:quran/features/quran/view/widgets/go_to_sheet.dart';
import 'package:quran/features/recitation/data/repos/recitation_repo_impl.dart';
import 'package:quran/features/recitation/view/cubit/recitation_cubit.dart';
import 'package:quran/features/translation/data/translation_repo_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../recitation/recitation_test.dart' show FakePlayer;

void main() {
  test('numbers typed in any digits', () {
    expect(ArabicText.parseInt(' ٦٠٤ '), 604);
    expect(ArabicText.parseInt('۱۲'), 12);
    expect(ArabicText.parseInt('12'), 12);
    expect(ArabicText.parseInt(''), isNull);
    expect(ArabicText.parseInt('٣أ'), isNull);
  });

  late AppSettingsCubit settings;
  late RecitationCubit recitation;

  late PrefsStorage storage;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await (FontLoader(AppText.quranFont)..addFont(rootBundle.load('assets/fonts/HafsSmart_08.ttf'))).load();
    SharedPreferences.setMockInitialValues({});
    storage = await PrefsStorage.create();
    AppDI.quranRepo = QuranRepoImpl(QuranLocalSource());
    AppDI.readingRepo = ReadingProgressRepoImpl(storage);
    AppDI.hifzRepo = HifzRepo(storage);
    AppDI.translationRepo = TranslationRepoImpl(rootDir: () => throw UnimplementedError());
    await AppDI.quranRepo.getJuzList();
  });

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 20; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await t.pump(const Duration(milliseconds: 60));
    }
  }

  Future<void> start(WidgetTester t, Widget home, {ReadingMode mode = ReadingMode.mushaf}) async {
    t.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.runAsync(() async {
      settings = AppSettingsCubit(storage);
      await settings.setReadingMode(mode);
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
        home: home,
      ),
    ));
    await settle(t);
  }

  testWidgets('a page outside the mushaf is refused with the range', (t) async {
    final pages = <int>[];
    final parts = <Juz>[];
    await start(t, Scaffold(body: GoToSheet(onPage: pages.add, onJuz: parts.add)));
    for (final wrong in ['', '0', '٦٠٥']) {
      await t.enterText(find.byType(TextField), wrong);
      await t.tap(find.text('فتح'));
      await t.pump();
      expect(find.text('اكتب رقمًا من ١ إلى ٦٠٤'), findsOneWidget, reason: wrong);
    }
    expect(pages, isEmpty);
    expect(find.byType(ActionChip), findsNWidgets(30));
  });

  for (final mode in ReadingMode.values) {
    testWidgets('the open reader moves to a page, then to a juz (${mode.name})', (t) async {
      await start(t, const ReaderPage.atPage(3), mode: mode);
      Future<void> openSheet() async {
        await t.tap(find.byTooltip('الانتقال إلى صفحة أو جزء'));
        await settle(t);
      }

      await openSheet();
      await t.enterText(find.byType(TextField), '٢٨٢');
      await t.tap(find.text('فتح'));
      await settle(t);
      expect(AppDI.readingRepo.getLastRead()?.ref, const AyahRef(17, 1));
      if (mode == ReadingMode.mushaf) expect(find.text('صفحة ٢٨٢'), findsOneWidget);

      await openSheet();
      await t.tap(find.widgetWithText(ActionChip, '٣٠'));
      await settle(t);
      expect(AppDI.readingRepo.getLastRead()?.ref, const AyahRef(78, 1));
      if (mode == ReadingMode.mushaf) expect(find.text('صفحة ٥٨٢'), findsOneWidget);
    });
  }
}
