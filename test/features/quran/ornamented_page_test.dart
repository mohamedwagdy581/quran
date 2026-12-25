import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/core/settings/app_settings_cubit.dart';
import 'package:quran/core/settings/app_settings_state.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/core/ui/app_text.dart';
import 'package:quran/features/quran/data/datasources/quran_local_source.dart';
import 'package:quran/features/quran/data/repos/quran_repo_impl.dart';
import 'package:quran/features/quran/data/repos/reading_progress_repo_impl.dart';
import 'package:quran/features/quran/domain/models/ayah.dart';
import 'package:quran/features/quran/domain/models/ayah_ref.dart';
import 'package:quran/features/quran/view/cubit/reader_cubit.dart';
import 'package:quran/features/quran/view/sections/mushaf_section.dart';
import 'package:quran/features/quran/view/widgets/fit_font_size.dart';
import 'package:quran/features/quran/view/widgets/ornamented_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final quran = QuranRepoImpl(QuranLocalSource());
  late AppSettingsCubit settings;
  late ReaderCubit reader;
  final tapped = <Ayah>[];

  setUpAll(() async {
    await (FontLoader(AppText.quranFont)..addFont(rootBundle.load('assets/fonts/HafsSmart_08.ttf'))).load();
  });

  Future<void> pumpPage(
    WidgetTester t,
    int page, {
    Size size = const Size(390, 844),
    double textScale = 1,
    MushafStyle style = MushafStyle.ornamented,
    AyahRef? playing,
  }) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    tapped.clear();
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      final storage = await PrefsStorage.create();
      settings = AppSettingsCubit(storage);
      await settings.setMushafStyle(style);
      reader = ReaderCubit(quran, ReadingProgressRepoImpl(storage));
      await reader.loadPage(page);
      await reader.pageAyahs(page);
    });
    await t.pumpWidget(MultiBlocProvider(
      providers: [BlocProvider.value(value: settings), BlocProvider.value(value: reader)],
      child: MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(size: size, textScaler: TextScaler.linear(textScale), boldText: textScale > 1),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(body: MushafSection(onAyahTap: tapped.add, playing: playing)),
          ),
        ),
      ),
    ));
    await t.pump();
  }

  Finder quranText() => find.byWidgetPredicate(
        (w) => w is RichText && w.text.style?.fontFamily == AppText.quranFont,
      );
  double fontSize(WidgetTester t) => t.widget<RichText>(quranText().first).text.style!.fontSize!;
  ScrollPosition inner(WidgetTester t) => t
      .state<ScrollableState>(find.descendant(of: find.byType(OrnamentedPage), matching: find.byType(Scrollable)))
      .position;

  test('fitFontSize picks the largest size that fits, or min', () {
    double fit(double h) => fitFontSize(maxHeight: h, min: 17, max: 30, heightAt: (s) => s * 20);
    expect(fit(500), closeTo(25, .25));
    expect(fit(500) * 20, lessThanOrEqualTo(500));
    expect(fit(5000), 30);
    expect(fit(100), 17);
  });

  for (final page in [1, 287, 552, 604]) {
    for (final size in const [Size(320, 568), Size(390, 844), Size(800, 1280)]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('page $page fits the frame on $size at text scale $scale', (t) async {
          await pumpPage(t, page, size: size, textScale: scale);
          expect(t.takeException(), isNull);
          expect(find.byType(OrnamentedPage), findsOneWidget);
          expect(fontSize(t), inInclusiveRange(17, 30));
          // Only the smallest text may need scrolling.
          if (fontSize(t) > 17) expect(inner(t).maxScrollExtent, 0);
        });
      }
    }
  }

  testWidgets('page 552 on a small phone scrolls inside the frame to its last ayah', (t) async {
    await pumpPage(t, 552, size: const Size(320, 568));
    expect(fontSize(t), 17);
    expect(inner(t).maxScrollExtent, greaterThan(0));
    inner(t).jumpTo(inner(t).maxScrollExtent);
    await t.pump();
    final frame = t.getRect(find.byType(OrnamentedPage));
    expect(t.getRect(quranText().last).bottom, lessThan(frame.bottom));
    expect(t.takeException(), isNull);
  });

  testWidgets('page 604 shows its three surah titles', (t) async {
    await pumpPage(t, 604);
    String title(int n) => 'سورة ${reader.state.surahs[n - 1].nameAr}';
    // The first one is also named in the line above the frame.
    expect(find.text(title(112)), findsNWidgets(2));
    expect(find.text(title(113)), findsOneWidget);
    expect(find.text(title(114)), findsOneWidget);
  });

  testWidgets('tapping an ayah reports it', (t) async {
    await pumpPage(t, 287);
    final box = t.getRect(quranText().first);
    await t.tapAt(box.topRight + const Offset(-60, 15));
    final first = (await reader.pageAyahs(287)).first;
    expect(tapped.single.ref, first.ref);
  });

  testWidgets('the ayah being recited is highlighted', (t) async {
    final first = (await t.runAsync(() => quran.getPageAyahs(287)))!.first;
    await pumpPage(t, 287, playing: first.ref);
    final spans = (t.widget<RichText>(quranText().first).text as TextSpan).children!.cast<TextSpan>();
    expect(spans.first.style?.backgroundColor, isNotNull);
    expect(spans[1].style?.backgroundColor, isNull);
    expect(spans.first.text, contains(first.text));
  });

  testWidgets('warif style stays the scrolling page at the chosen size', (t) async {
    await pumpPage(t, 287, style: MushafStyle.warif);
    expect(find.byType(OrnamentedPage), findsNothing);
    final text = t.widgetList<Text>(find.byType(Text)).firstWhere((w) => w.style?.fontFamily == AppText.quranFont);
    expect(text.style!.fontSize, 28);
    expect(text.style!.height, 2.0);
  });
}
