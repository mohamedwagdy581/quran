import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/core/di/app_di.dart';
import 'package:quran/core/settings/app_settings_cubit.dart';
import 'package:quran/core/settings/app_settings_state.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/core/ui/app_text.dart';
import 'package:quran/core/ui/app_theme.dart';
import 'package:quran/features/hifz/data/hifz_repo.dart';
import 'package:quran/features/hifz/view/hifz_bars.dart';
import 'package:quran/features/hifz/view/hifz_cubit.dart';
import 'package:quran/features/quran/data/datasources/quran_local_source.dart';
import 'package:quran/features/quran/data/repos/quran_repo_impl.dart';
import 'package:quran/features/quran/data/repos/reading_progress_repo_impl.dart';
import 'package:quran/features/quran/domain/models/ayah_ref.dart';
import 'package:quran/features/quran/view/pages/reader_page.dart';
import 'package:quran/features/quran/view/widgets/mushaf_page.dart';
import 'package:quran/features/recitation/data/repos/recitation_repo_impl.dart';
import 'package:quran/features/recitation/view/cubit/recitation_cubit.dart';
import 'package:quran/features/translation/data/translation_repo_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../recitation/recitation_test.dart' show FakePlayer;

void main() {
  late AppSettingsCubit settings;
  late RecitationCubit recitation;
  late PrefsStorage storage;
  final shot = GlobalKey();

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await (FontLoader(AppText.quranFont)..addFont(rootBundle.load('assets/fonts/HafsSmart_08.ttf'))).load();
    SharedPreferences.setMockInitialValues({});
    storage = await PrefsStorage.create();
    AppDI.quranRepo = QuranRepoImpl(QuranLocalSource());
    AppDI.readingRepo = ReadingProgressRepoImpl(storage);
    AppDI.hifzRepo = HifzRepo(storage);
    AppDI.translationRepo = TranslationRepoImpl(rootDir: () => throw UnimplementedError());
    await AppDI.quranRepo.getSurahs();
  });

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 12; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<HifzCubit> open(WidgetTester t, int page,
      {Size size = const Size(390, 844), MushafStyle style = MushafStyle.warif, bool dark = false}) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.runAsync(() async {
      for (final p in [2, 3, 42, 603, 604]) {
        await AppDI.quranRepo.getPageLines(p);
        await AppDI.quranRepo.getPageTajweed(p);
      }
      await AppDI.hifzRepo.saveMistakes({});
      settings = AppSettingsCubit(storage);
      await settings.setReadingMode(ReadingMode.mushaf);
      await settings.setMushafStyle(style);
      recitation = RecitationCubit(
        RecitationRepoImpl(storage, rootDir: () => throw UnimplementedError()),
        AppDI.quranRepo,
        FakePlayer(),
      );
    });
    addTearDown(recitation.close);
    await t.pumpWidget(MultiBlocProvider(
      providers: [BlocProvider.value(value: settings), BlocProvider.value(value: recitation)],
      child: RepaintBoundary(
        key: shot,
        child: MaterialApp(
          theme: dark ? AppTheme.dark() : AppTheme.light(),
          builder: (_, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
          home: ReaderPage.atPage(page),
        ),
      ),
    ));
    await settle(t);
    return t.element(find.byType(MushafPage).first).read<HifzCubit>();
  }

  Future<void> picture(WidgetTester t, String name) async {
    const dir = String.fromEnvironment('SHOTS');
    if (dir.isEmpty) return;
    await t.runAsync(() async {
      final image = await (shot.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$dir/hifz_$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  /// Every line of the page with the size of its text at a fixed font size.
  List<(String, double)> lines(WidgetTester t) => [
        for (final e in find.byWidgetPredicate((w) => w is RichText && w.text.style?.fontFamily == AppText.quranFont).evaluate())
          if (e.widget case final RichText w)
            () {
              final p = TextPainter(text: TextSpan(style: const TextStyle(fontFamily: AppText.quranFont, fontSize: 50), children: (w.text as TextSpan).children), textDirection: TextDirection.rtl)..layout();
              return (w.text.toPlainText(includeSemanticsLabels: false), p.width);
            }(),
      ];

  testWidgets('hiding moves nothing and changes no text', (t) async {
    final hifz = await open(t, 3, style: MushafStyle.tajweed);
    final before = lines(t);
    await t.runAsync(() => hifz.start(2, from: 8, to: 12));
    await settle(t);
    await picture(t, 'start_tajweed');
    final after = lines(t);
    expect(after.map((l) => l.$1), before.map((l) => l.$1));
    for (final (i, l) in after.indexed) {
      expect(l.$2, closeTo(before[i].$2, .5), reason: 'line $i');
    }
    expect(t.takeException(), isNull);
  });

  testWidgets('from an ayah: choose, tap the page for words, back leaves the mode', (t) async {
    final hifz = await open(t, 604, size: const Size(320, 568));
    await t.tapAt(t.getCenter(find.byWidgetPredicate(
        (w) => w is RichText && w.text.style?.fontFamily == AppText.quranFont && w.text.toPlainText().contains('\ue95a')).first));
    await settle(t);
    await t.tap(find.text('تسميع'));
    await settle(t);
    await picture(t, 'sheet');
    await t.tap(find.text('ابدأ التسميع'));
    await settle(t);
    expect(hifz.state.active, isTrue);
    expect(find.byType(HifzBar), findsOneWidget);
    expect(t.takeException(), isNull);

    await t.tapAt(t.getCenter(find.byType(MushafPage)));
    await settle(t);
    expect(hifz.state.words, 1);
    expect(find.byType(BottomSheet), findsNothing);
    await t.tap(find.text('آية'));
    await t.pump();
    await t.tap(find.byTooltip('أخطأت في هذه الآية'));
    await settle(t);
    expect(hifz.state.mistakes, hasLength(1));
    await picture(t, 'small');

    await t.binding.handlePopRoute();
    await settle(t);
    expect(hifz.state.active, isFalse);
    expect(find.byType(ReaderPage), findsOneWidget);
    expect(find.byTooltip('المزيد'), findsOneWidget);
  });

  testWidgets('the menu opens the sheet with the page and the mistakes', (t) async {
    final hifz = await open(t, 3, dark: true);
    await t.runAsync(() => hifz.start(2, from: 255, to: 255));
    await settle(t);
    await t.runAsync(hifz.toggleMistake);
    hifz.stop();
    await settle(t);
    await t.tap(find.byTooltip('المزيد'));
    await settle(t);
    await t.tap(find.text('اختبر حفظك'));
    await settle(t);
    expect(find.text('آيات تحتاج إلى مراجعة'), findsOneWidget);
    await t.tap(find.byIcon(Icons.flag));
    await settle(t);
    expect(hifz.state.current, const AyahRef(2, 255));
    expect(find.text('٤٢'), findsOneWidget, reason: 'the page follows');
    await t.runAsync(() async => hifz.nextWord());
    await settle(t);
    await picture(t, 'dark');
  });

  testWidgets('the page turns when the recitation passes its end', (t) async {
    final hifz = await open(t, 2);
    await t.runAsync(() => hifz.start(2, from: 5, to: 6));
    await settle(t);
    hifz.nextAyah();
    await settle(t);
    expect(find.text('٢'), findsOneWidget);
    hifz.nextWord();
    await settle(t);
    expect(find.text('٣'), findsOneWidget);
  });
}
