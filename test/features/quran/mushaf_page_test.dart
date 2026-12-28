import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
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
import 'package:quran/features/quran/domain/models/mushaf_line.dart';
import 'package:quran/features/quran/view/widgets/mushaf_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final quran = QuranRepoImpl(QuranLocalSource());
  late AppSettingsCubit settings;
  late ReaderCubit reader;
  final tapped = <Ayah>[];
  final shot = GlobalKey();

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
    double zoom = 1,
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
      await settings.setMushafZoom(zoom);
      reader = ReaderCubit(quran, ReadingProgressRepoImpl(storage));
      await reader.loadPage(page);
      await reader.pageAyahs(page);
      await reader.pageLines(page);
      await reader.pageTajweed(page);
    });
    await t.pumpWidget(MultiBlocProvider(
      providers: [BlocProvider.value(value: settings), BlocProvider.value(value: reader)],
      child: MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(size: size, textScaler: TextScaler.linear(textScale), boldText: textScale > 1),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(body: RepaintBoundary(key: shot, child: MushafSection(onAyahTap: tapped.add, playing: playing))),
          ),
        ),
      ),
    ));
    for (var i = 0; i < 4; i++) {
      await t.pump();
    }
    if (const String.fromEnvironment('SHOTS') case final dir when dir.isNotEmpty) {
      await t.runAsync(() async {
        final image = await (shot.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 2);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$dir/p${page}_${style.name}_${size.width.round()}_$zoom.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
    }
  }

  // Lines of the page: the Quran text, without titles.
  Finder quranText() => find.byWidgetPredicate(
        (w) => w is RichText && w.text.style?.fontFamily == AppText.quranFont,
      );
  double fontSize(WidgetTester t) => t.widget<RichText>(quranText().first).text.style!.fontSize!;
  ScrollPosition inner(WidgetTester t) => t
      .state<ScrollableState>(find.descendant(of: find.byType(MushafPage), matching: find.byType(Scrollable)))
      .position;

  test('every page has the lines of the print, with every word once', () async {
    for (var page = 1; page <= 604; page++) {
      final ayahs = await quran.getPageAyahs(page);
      final lines = await quran.getPageLines(page);
      expect(lines, hasLength(page <= 2 ? 8 : 15), reason: 'page $page');
      final text = [
        for (final l in lines.whereType<MushafText>())
          for (final p in l.parts) p.ayah.text.substring(p.start, p.end),
      ].join(' ');
      expect(text, ayahs.map((a) => a.text).join(' '), reason: 'page $page');
    }
  });

  test('page 3 ends with the end of ayah 16 and its number, as printed', () async {
    final last = (await quran.getPageLines(3)).last as MushafText;
    final part = last.parts.single;
    expect(part.ayah.ref, const AyahRef(2, 16));
    expect(part.end, part.ayah.text.length);
    expect(last.words, 8);
  });

  test('titles and basmalas sit where the print has them', () async {
    final p76 = await quran.getPageLines(76), p77 = await quran.getPageLines(77);
    expect((p76.last as MushafTitle).surahNumber, 4);
    expect(p77.first, isA<MushafBasmala>());
    // At-Tawbah has no basmala.
    final p187 = await quran.getPageLines(187);
    expect(p187[0], isA<MushafTitle>());
    expect(p187[1], isA<MushafText>());
  });

  for (final style in MushafStyle.values) {
    for (final page in [1, 3, 76, 552, 604]) {
      for (final (size, scale) in const [(Size(320, 568), 2.0), (Size(430, 740), 1.0), (Size(800, 1180), 1.0), (Size(740, 340), 1.0)]) {
        testWidgets('${style.name} page $page fits $size at text scale $scale', (t) async {
          await pumpPage(t, page, size: size, textScale: scale, style: style);
          expect(t.takeException(), isNull);
          final box = t.getRect(find.byType(MushafPage));
          for (final e in quranText().evaluate()) {
            // The text box has half a letter of room on each side.
            final r = t.getRect(find.byWidget(e.widget)).deflate(fontSize(t) / 2);
            expect(r.left, greaterThanOrEqualTo(box.left));
            expect(r.right, lessThanOrEqualTo(box.right));
          }
          // Only a screen too short for 15 readable lines scrolls.
          if (size.width == 430) {
            expect(inner(t).maxScrollExtent, 0);
            expect(fontSize(t), greaterThan(19));
          }
          if (inner(t).maxScrollExtent > 0) {
            inner(t).jumpTo(inner(t).maxScrollExtent);
            await t.pump();
            expect(t.getRect(quranText().last).bottom, lessThan(box.bottom));
          }
        });
      }
    }
  }

  for (final width in [360.0, 393.0, 430.0]) {
    testWidgets('no line of the mushaf wraps or passes the margins at $width', (t) async {
      t.view
        ..physicalSize = Size(width, 740)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final (surahs, basmala) = (await t.runAsync(() async => (await quran.getSurahs(), await quran.basmalaText())))!;
      for (var page = 1; page <= 604; page++) {
        final (ayahs, lines) =
            (await t.runAsync(() async => (await quran.getPageAyahs(page), await quran.getPageLines(page))))!;
        await t.pumpWidget(MaterialApp(
          home: Scaffold(
            body: MushafPage(
              page: page,
              lines: lines,
              ayahs: ayahs,
              surahs: surahs,
              basmala: basmala,
              span: (p) => TextSpan(text: p.ayah.text.substring(p.start, p.end)),
              framed: page.isEven,
              style: const TextStyle(color: Colors.black),
            ),
          ),
        ));
        double? full;
        for (final (i, e) in quranText().evaluate().indexed) {
          final text = e.renderObject! as RenderParagraph;
          final length = text.text.toPlainText().length;
          final boxes = text.getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: length));
          final where = 'page $page, text line ${i + 1}';
          expect(boxes.map((b) => b.top.round()).toSet(), hasLength(1), reason: '$where wraps');
          Offset at(double x) => text.localToGlobal(Offset(x, 0));
          final left = at(boxes.map((b) => b.left).reduce(math.min)).dx;
          final right = at(boxes.map((b) => b.right).reduce(math.max)).dx;
          final shown = right - left;
          expect(left, greaterThan(page.isEven ? 23 : 4), reason: where);
          expect(right, lessThan(width - (page.isEven ? 23 : 4)), reason: where);
          if (page == 3 || page == 5) expect(shown, closeTo(full ??= shown, 1), reason: where);
        }
      }
    }, timeout: const Timeout(Duration(minutes: 2)));
  }

  testWidgets('a larger text runs on and scrolls, in any style', (t) async {
    await pumpPage(t, 3, size: const Size(430, 740));
    final printed = fontSize(t);
    for (final style in MushafStyle.values) {
      await pumpPage(t, 3, size: const Size(430, 740), style: style, zoom: 2.2);
      expect(fontSize(t), greaterThan(printed * 1.8));
      expect(inner(t).maxScrollExtent, greaterThan(0));
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('page 604 shows its three surah titles', (t) async {
    await pumpPage(t, 604);
    String title(int n) => 'سورة ${reader.state.surahs[n - 1].nameAr}';
    // The first one is also named in the line above the page.
    expect(find.text(title(112)), findsNWidgets(2));
    expect(find.text(title(113)), findsOneWidget);
    expect(find.text(title(114)), findsOneWidget);
  });

  testWidgets('tapping an ayah reports it, on squeezed lines too', (t) async {
    await pumpPage(t, 3);
    final first = (await reader.pageAyahs(3)).first;
    final box = t.getRect(quranText().first);
    await t.tapAt(box.centerRight + const Offset(-40, 0));
    expect(tapped.single.ref, first.ref);

    await pumpPage(t, 552);
    final squeezed = find.descendant(
      of: find.byWidgetPredicate((w) => w is Transform && w.transform.storage[0] < .99),
      matching: quranText(),
    );
    expect(squeezed, findsWidgets);
    await t.tapAt(t.getCenter(squeezed.first));
    expect(tapped, hasLength(1));
  });

  testWidgets('the ayah being recited is highlighted, and only it', (t) async {
    final first = (await t.runAsync(() => quran.getPageAyahs(287)))!.first;
    await pumpPage(t, 287, playing: first.ref);
    final marked = StringBuffer();
    for (final w in t.widgetList<RichText>(quranText())) {
      for (final s in (w.text as TextSpan).children!.cast<TextSpan>()) {
        if (s.style?.backgroundColor != null) marked.write('${s.text} ');
      }
    }
    expect('$marked'.trim(), first.text);
  });

  testWidgets('clearer letters are on at first and can be turned off', (t) async {
    await pumpPage(t, 3);
    List<Shadow>? shadows() => t.widget<RichText>(quranText().first).text.style!.shadows;
    expect(shadows(), isNotEmpty);
    await t.runAsync(() => settings.setBoldMushaf(false));
    await t.pump();
    expect(shadows(), isNull);
  });
}
