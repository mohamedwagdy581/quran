import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/core/settings/app_settings_cubit.dart';
import 'package:quran/core/settings/app_settings_state.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/core/ui/app_colors.dart';
import 'package:quran/core/ui/app_text.dart';
import 'package:quran/features/quran/data/datasources/quran_local_source.dart';
import 'package:quran/features/quran/data/repos/quran_repo_impl.dart';
import 'package:quran/features/quran/data/repos/reading_progress_repo_impl.dart';
import 'package:quran/features/quran/domain/models/ayah.dart';
import 'package:quran/features/quran/domain/models/tajweed.dart';
import 'package:quran/features/quran/domain/repos/quran_repo.dart';
import 'package:quran/features/quran/view/cubit/reader_cubit.dart';
import 'package:quran/features/quran/view/sections/mushaf_section.dart';
import 'package:quran/features/quran/view/widgets/tajweed_colors.dart';
import 'package:quran/features/quran/view/widgets/tajweed_legend.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final quran = QuranRepoImpl(QuranLocalSource());
  late AppSettingsCubit settings;
  final tapped = <Ayah>[];

  setUpAll(() async {
    await (FontLoader(AppText.quranFont)..addFont(rootBundle.load('assets/fonts/HafsSmart_08.ttf'))).load();
  });

  test('every rule lies on letters of its ayah, in order, over the whole Quran', () async {
    var count = 0;
    final rules = <TajweedRule>{};
    for (var page = 1; page <= QuranRepo.pageCount; page++) {
      final ayahs = await quran.getPageAyahs(page);
      final tajweed = await quran.getPageTajweed(page);
      expect(tajweed.keys, ayahs.map((a) => a.id));
      for (final a in ayahs) {
        var at = 0;
        for (final r in tajweed[a.id]!) {
          expect(r.start, greaterThanOrEqualTo(at), reason: '${a.ref}');
          expect(r.end, greaterThan(r.start), reason: '${a.ref}');
          at = r.end;
          final letters = a.text.substring(r.start, r.end);
          expect(letters.contains(' '), isFalse, reason: '${a.ref}');
          expect(letters.replaceAll('\u200f', ''), isNotEmpty, reason: '${a.ref}');
          rules.add(r.rule);
          count++;
        }
        // The ayah-end mark is never coloured.
        expect(at, lessThan(a.text.length), reason: '${a.ref}');
      }
    }
    expect(rules, TajweedRule.values.toSet());
    expect(count, 59974);
  });

  test('Al-Fatiha 1 and 7: the known rules', () async {
    final page = await quran.getPageTajweed(1);
    List<TajweedRule> of(int id) => [for (final r in page[id]!) r.rule];
    // بسم ٱلله ٱلرحمٰن ٱلرحيم: wasl, wasl + lam, dagger alif, wasl + lam, the final ya.
    expect(of(1), [
      TajweedRule.silent,
      TajweedRule.silent,
      TajweedRule.madd2,
      TajweedRule.silent,
      TajweedRule.madd246,
    ]);
    // ٱلضآلين holds the only six-count madd of the surah.
    expect(of(7).where((r) => r == TajweedRule.madd6), hasLength(1));
    expect([for (var i = 1; i < 7; i++) ...of(i)], isNot(contains(TajweedRule.madd6)));
  });

  group('a colour never covers a letter the rule is not about', () {
    /// Rules of the [word]th word (from 0) of the ayah.
    Future<List<TajweedRule>> word(int page, int surah, int ayah, int word) async {
      final a = (await quran.getPageAyahs(page)).firstWhere((a) => a.surahNumber == surah && a.number == ayah);
      final runs = (await quran.getPageTajweed(page))[a.id]!;
      var start = 0;
      for (var i = 0; i < word; i++) {
        start = a.text.indexOf(' ', start) + 1;
      }
      final end = a.text.indexOf(' ', start);
      return [for (final r in runs) if (r.start < end && r.end > start) r.rule];
    }

    test('idgham without ghunnah: the noon is silent, the lam after it is not', () async {
      // إِن لَّبِثْتُمْ
      expect(await word(287, 17, 52, 5), [TajweedRule.silent]);
      expect(await word(287, 17, 52, 6), isEmpty);
    });

    test('a letter that carries tanween is never marked silent', () async {
      // هُدًى لِّلْمُتَّقِينَ
      expect(await word(2, 2, 2, 5), isEmpty);
      expect(await word(2, 2, 2, 6), isNot(contains(TajweedRule.silent)));
    });

    test('ikhfa colours the noon, not the letter after it', () async {
      // لِلْإِنسَٰنِ, then مِّن دُونِهِۦ
      expect(await word(287, 17, 53, 13), [TajweedRule.ghunnah, TajweedRule.madd2]);
      expect(await word(287, 17, 56, 5), [TajweedRule.madd2]);
    });

    test('a lam joined to a sounded letter is not marked silent', () async {
      // ٱلدِّينِ: only the wasl and the madd at the stop.
      expect(await word(1, 1, 4, 2), [TajweedRule.silent, TajweedRule.madd246]);
    });
  });

  Future<void> pumpPage(WidgetTester t, int page, {Size size = const Size(390, 844), bool dark = false}) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    tapped.clear();
    late ReaderCubit reader;
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      final storage = await PrefsStorage.create();
      settings = AppSettingsCubit(storage);
      await settings.setMushafStyle(MushafStyle.tajweed);
      reader = ReaderCubit(quran, ReadingProgressRepoImpl(storage));
      await reader.loadPage(page);
      await reader.pageAyahs(page);
      await reader.pageLines(page);
      await reader.pageTajweed(page);
    });
    await t.pumpWidget(MultiBlocProvider(
      providers: [BlocProvider.value(value: settings), BlocProvider.value(value: reader)],
      child: MaterialApp(
        theme: dark ? ThemeData.dark() : null,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(body: MushafSection(onAyahTap: tapped.add)),
        ),
      ),
    ));
    await t.pump();
    // The colours arrive a moment after the text.
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await t.pump();
  }

  List<RichText> quranText(WidgetTester t) => t
      .widgetList<RichText>(
        find.byWidgetPredicate((w) => w is RichText && w.text.style?.fontFamily == AppText.quranFont),
      )
      .toList();

  testWidgets('the page is coloured and its text is untouched', (t) async {
    await pumpPage(t, 287);
    final ayahs = (await t.runAsync(() => quran.getPageAyahs(287)))!;
    final lines = quranText(t);
    expect(lines.map((l) => l.text.toPlainText()).join(' '), ayahs.map((a) => a.text).join(' '));
    final used = <Color>{};
    for (final l in lines) {
      l.text.visitChildren((s) {
        if (s.style?.color case final c?) used.add(c);
        // The heavier letters are drawn in the letters' own colour.
        if (s.style?.shadows case final shadows?) expect(shadows.map((x) => x.color).toSet(), {s.style!.color});
        return true;
      });
    }
    const colors = TajweedColors.light;
    expect(used, containsAll([colors.of(TajweedRule.ghunnah), colors.of(TajweedRule.qalqalah)]));
    expect(find.byType(TajweedLegend), findsOneWidget);
    expect(find.text('قلقلة'), findsOneWidget);
  });

  testWidgets('plain and coloured letters both report the tapped ayah', (t) async {
    await pumpPage(t, 287);
    final box = t.getRect(find.byWidget(quranText(t).first));
    for (var x = 40.0; x < 220; x += 15) {
      await t.tapAt(box.centerRight + Offset(-x, 0));
    }
    expect(tapped, hasLength(12));
    expect(tapped.map((a) => a.number).toSet(), {50});
  });

  testWidgets('switching back to the frame removes colours and legend', (t) async {
    await pumpPage(t, 287);
    await settings.setMushafStyle(MushafStyle.ornamented);
    await t.pump();
    expect(find.byType(TajweedLegend), findsNothing);
  });

  for (final size in const [Size(320, 568), Size(800, 1280)]) {
    testWidgets('legend and page fit on $size', (t) async {
      await pumpPage(t, 552, size: size, dark: true);
      expect(t.takeException(), isNull);
      expect(find.byType(TajweedLegend), findsOneWidget);
    });
  }

  test('every colour is readable on the page (3:1 for large text) and distinct', () {
    double contrast(Color a, Color b) {
      final x = a.computeLuminance() + .05, y = b.computeLuminance() + .05;
      return x > y ? x / y : y / x;
    }

    for (final (colors, paper) in [
      (TajweedColors.light, AppColors.paper),
      (TajweedColors.dark, AppColors.nightBackground),
    ]) {
      final all = TajweedRule.values.map(colors.of).toList();
      expect(all.toSet(), hasLength(TajweedRule.values.length));
      for (final c in all) {
        expect(contrast(c, paper), greaterThan(3.5), reason: '$c');
      }
    }
  });
}
