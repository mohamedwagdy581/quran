import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/core/settings/app_settings_cubit.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/features/quran/data/datasources/quran_local_source.dart';
import 'package:quran/features/quran/data/repos/quran_repo_impl.dart';
import 'package:quran/features/quran/data/repos/reading_progress_repo_impl.dart';
import 'package:quran/features/quran/view/cubit/reader_cubit.dart';
import 'package:quran/features/quran/view/sections/verses_section.dart';
import 'package:quran/features/settings/view/sections/translation_section.dart';
import 'package:quran/features/translation/domain/translation.dart';
import 'package:quran/features/translation/domain/translation_repo.dart';
import 'package:quran/features/translation/view/translation_cubit.dart';
import 'package:quran/features/translation/view/translation_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Answers only when the test completes the request.
class _FakeRepo implements TranslationRepo {
  final asked = <(Translation, int)>[];
  final _pending = <(Translation, int), Completer<Map<int, AyahTranslation>>>{};

  @override
  Future<Map<int, AyahTranslation>> surah(Translation t, int surah) {
    asked.add((t, surah));
    return (_pending[(t, surah)] = Completer()).future;
  }

  void answer(Translation t, int surah, Map<int, AyahTranslation> ayahs) => _pending[(t, surah)]!.complete(ayahs);
  void fail(Translation t, int surah) => _pending[(t, surah)]!.completeError(Exception('offline'));
}

void main() {
  late _FakeRepo repo;
  setUp(() => repo = _FakeRepo());

  group('cubit', () {
    test('a late answer for the old language is dropped', () async {
      final cubit = TranslationCubit(repo);
      cubit.load(Translation.english, 1);
      cubit.load(Translation.french, 1);
      repo.answer(Translation.french, 1, {1: const AyahTranslation('fr', '')});
      repo.answer(Translation.english, 1, {1: const AyahTranslation('en', '')});
      await pumpEventQueue();
      expect(cubit.state.translation, Translation.french);
      expect(cubit.state.ayahs[1]!.text, 'fr');
    });

    test('a late failure for the old surah is dropped', () async {
      final cubit = TranslationCubit(repo);
      cubit.load(Translation.english, 1);
      cubit.load(Translation.english, 2);
      repo.fail(Translation.english, 1);
      await pumpEventQueue();
      expect(cubit.state.failed, isFalse);
      expect(cubit.state.loading, isTrue);
    });

    test('changing surah never shows the old surah\'s text', () async {
      final cubit = TranslationCubit(repo);
      cubit.load(Translation.english, 1);
      repo.answer(Translation.english, 1, {1: const AyahTranslation('one', '')});
      await pumpEventQueue();
      cubit.load(Translation.english, 2);
      expect(cubit.state.ayahs, isEmpty);
    });

    test('asking again for what is shown does nothing; turning off clears it', () async {
      final cubit = TranslationCubit(repo);
      cubit.load(Translation.english, 1);
      cubit.load(Translation.english, 1);
      expect(repo.asked, hasLength(1));
      cubit.load(null, 1);
      repo.answer(Translation.english, 1, {1: const AyahTranslation('en', '')});
      await pumpEventQueue();
      expect(cubit.state.ayahs, isEmpty);
      expect(cubit.state.loading, isFalse);
    });

    test('closing while loading is safe', () async {
      final cubit = TranslationCubit(repo);
      cubit.load(Translation.english, 1);
      await cubit.close();
      repo.answer(Translation.english, 1, const {});
      await pumpEventQueue();
    });
  });

  group('reader', () {
    late AppSettingsCubit settings;
    late ReaderCubit reader;

    Future<void> pump(WidgetTester t, {Translation? translation, int surah = 112}) async {
      t.view
        ..physicalSize = const Size(320, 900)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.runAsync(() async {
        SharedPreferences.setMockInitialValues({});
        final storage = await PrefsStorage.create();
        settings = AppSettingsCubit(storage);
        await settings.setTranslation(translation);
        reader = ReaderCubit(QuranRepoImpl(QuranLocalSource()), ReadingProgressRepoImpl(storage));
        await reader.load(surah);
      });
      await t.pumpWidget(MultiBlocProvider(
        providers: [
          BlocProvider.value(value: settings),
          BlocProvider.value(value: reader),
          BlocProvider(create: (_) => TranslationCubit(repo)),
        ],
        child: MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(body: VersesSection(onAyahTap: (_) {})),
          ),
        ),
      ));
      await t.pump();
      addTearDown(() => t.pumpWidget(const SizedBox())); // lets the save timer end
    }

    Map<int, AyahTranslation> ayahs(String word) => {for (var i = 1; i <= 4; i++) i: AyahTranslation('$word $i[1]', '[1] note')};

    testWidgets('off: nothing is asked for or shown', (t) async {
      await pump(t);
      expect(repo.asked, isEmpty);
      expect(find.textContaining('QuranEnc'), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      await t.pump(const Duration(seconds: 1));
    });

    testWidgets('english: LTR text under each ayah, and the credit once under the title', (t) async {
      await pump(t, translation: Translation.english);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      repo.answer(Translation.english, 112, ayahs('verse'));
      await t.pump();
      await t.pump();
      for (var i = 1; i <= 4; i++) {
        final text = t.widget<Text>(find.text('verse $i[1]'));
        expect(text.textDirection, TextDirection.ltr);
      }
      expect(find.text(Translation.english.credit), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(t.takeException(), isNull);
      await t.pump(const Duration(seconds: 1));
    });

    testWidgets('switching the language in settings reloads; urdu is RTL', (t) async {
      await pump(t, translation: Translation.english);
      repo.answer(Translation.english, 112, ayahs('verse'));
      await t.pump();
      await settings.setTranslation(Translation.urdu);
      await t.pump();
      await t.pump();
      expect(find.text('verse 1[1]'), findsNothing);
      repo.answer(Translation.urdu, 112, ayahs('آیت'));
      await t.pump();
      await t.pump();
      expect(t.widget<Text>(find.text('آیت 1[1]')).textDirection, TextDirection.rtl);
      await t.pump(const Duration(seconds: 1));
    });

    testWidgets('failure: the ayahs stay, with a retry that reloads', (t) async {
      await pump(t, translation: Translation.english);
      repo.fail(Translation.english, 112);
      await t.pump();
      await t.pump();
      expect(find.text(reader.state.ayahs.first.text), findsOneWidget);
      expect(find.text('تعذّر تحميل الترجمة'), findsOneWidget);
      await t.tap(find.text('حاول مرة أخرى'));
      await t.pump();
      repo.answer(Translation.english, 112, ayahs('verse'));
      await t.pump();
      await t.pump();
      expect(find.text('verse 1[1]'), findsOneWidget);
      expect(find.text('تعذّر تحميل الترجمة'), findsNothing);
      await t.pump(const Duration(seconds: 1));
    });

    testWidgets('sheet shows the text, its footnotes and the credit', (t) async {
      await pump(t);
      await t.pumpWidget(MaterialApp(
        home: Scaffold(
          body: TranslationSheet(
            ayah: reader.state.ayahs.first,
            surahName: 'الإخلاص',
            translation: Translation.english,
            repo: repo,
          ),
        ),
      ));
      repo.fail(Translation.english, 112);
      await t.pump();
      await t.pump();
      await t.tap(find.text('حاول مرة أخرى'));
      repo.answer(Translation.english, 112, ayahs('verse'));
      await t.pump();
      await t.pump();
      expect(find.text('verse 1[1]'), findsOneWidget);
      expect(find.text('[1] note'), findsOneWidget);
      expect(find.text(Translation.english.credit), findsOneWidget);
    });

    testWidgets('settings card: off first, then five languages, with the credit of the chosen one', (t) async {
      await pump(t);
      await t.pumpWidget(BlocProvider.value(
        value: settings,
        child: const MaterialApp(home: Scaffold(body: SingleChildScrollView(child: TranslationSection()))),
      ));
      expect(find.text('بدون ترجمة'), findsOneWidget);
      for (final l in Translation.values) {
        expect(find.text(l.language), findsOneWidget);
      }
      expect(find.textContaining('QuranEnc'), findsNothing);
      await t.tap(find.text('Türkçe'));
      await t.pump();
      expect(settings.state.translation, Translation.turkish);
      expect(find.text(Translation.turkish.credit), findsOneWidget);
      await t.tap(find.text('بدون ترجمة'));
      await t.pump();
      expect(settings.state.translation, isNull);
    });
  });
}
