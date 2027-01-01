import 'package:flutter_test/flutter_test.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/features/hifz/data/hifz_repo.dart';
import 'package:quran/features/hifz/view/hifz_cubit.dart';
import 'package:quran/features/quran/data/datasources/quran_local_source.dart';
import 'package:quran/features/quran/data/repos/quran_repo_impl.dart';
import 'package:quran/features/quran/domain/models/ayah.dart';
import 'package:quran/features/quran/domain/models/ayah_ref.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final quran = QuranRepoImpl(QuranLocalSource());
  late HifzRepo repo;
  late HifzCubit cubit;
  late List<Ayah> ikhlas;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    repo = HifzRepo(await PrefsStorage.create());
    cubit = HifzCubit(quran, repo);
    ikhlas = await quran.getSurahAyahs(112);
  });

  String? hidden(Ayah a) => switch (cubit.state.hiddenIn(a)) {
        (:final start, :final end) => a.text.substring(start, end),
        null => null,
      };
  List<String> words(Ayah a) => a.text.split(' ')..removeLast();

  test('at first the whole range is hidden, and nothing outside it', () async {
    await cubit.start(112, from: 2, to: 3);
    expect(hidden(ikhlas[0]), isNull);
    expect(hidden(ikhlas[1]), words(ikhlas[1]).join(' '));
    expect(hidden(ikhlas[2]), words(ikhlas[2]).join(' '));
    expect(hidden(ikhlas[3]), isNull);
    expect(cubit.state.current, const AyahRef(112, 2));
  });

  test('the number of an ayah is never hidden, in the whole Quran', () async {
    for (var s = 1; s <= 114; s++) {
      await cubit.start(s, from: 1, to: 999);
      for (final a in cubit.state.ayahs) {
        final h = cubit.state.hiddenIn(a)!;
        expect(h.start, 0);
        expect(a.text.substring(h.end).trim().replaceAll('\u200f', ''), hasLength(1), reason: '${a.ref}');
      }
    }
  });

  test('word by word, on into the next ayah', () async {
    await cubit.start(112, from: 1, to: 2);
    final first = words(ikhlas[0]);
    cubit.nextWord();
    expect(hidden(ikhlas[0]), first.skip(1).join(' '));
    for (var i = 1; i < first.length; i++) {
      cubit.nextWord();
    }
    expect(hidden(ikhlas[0]), isNull);
    expect(cubit.state.current, const AyahRef(112, 1));
    cubit.nextWord();
    expect(cubit.state.current, const AyahRef(112, 2));
    expect(hidden(ikhlas[1]), words(ikhlas[1]).skip(1).join(' '));
  });

  test('ayah by ayah: finishes the one begun, then shows a whole one', () async {
    await cubit.start(112, from: 1, to: 4);
    cubit
      ..nextWord()
      ..nextAyah();
    expect(hidden(ikhlas[0]), isNull);
    expect(hidden(ikhlas[1]), isNotNull);
    cubit.nextAyah();
    expect(hidden(ikhlas[1]), isNull);
    expect(cubit.state.done, isFalse);
    cubit
      ..nextAyah()
      ..nextAyah();
    expect(cubit.state.done, isTrue);
    final end = cubit.state;
    cubit
      ..nextWord()
      ..nextAyah();
    expect(cubit.state, end);
    cubit.restart();
    expect(hidden(ikhlas[0]), isNotNull);
    expect(cubit.state.done, isFalse);
  });

  test('a range written backwards or past the end is put right', () async {
    await cubit.start(112, from: 9, to: 2);
    expect(cubit.state.ayahs.map((a) => a.number), [2, 3, 4]);
  });

  test('mistakes are kept by ayah, in mushaf order, until taken away', () async {
    await cubit.start(112, from: 1, to: 4);
    cubit
      ..nextAyah()
      ..nextWord();
    await cubit.toggleMistake();
    expect(cubit.state.mistakes, {const AyahRef(112, 2)});
    await cubit.start(2, from: 255, to: 255);
    await cubit.toggleMistake();
    final again = HifzCubit(quran, repo);
    expect(again.state.mistakes.toList(), const [AyahRef(2, 255), AyahRef(112, 2)]);
    await again.removeMistake(const AyahRef(112, 2));
    expect(repo.mistakes(), {const AyahRef(2, 255)});
  });

  test('stopping shows everything and keeps the mistakes', () async {
    await cubit.start(112, from: 1, to: 4);
    await cubit.toggleMistake();
    cubit.stop();
    expect(cubit.state.active, isFalse);
    expect(ikhlas.map(hidden), everyElement(isNull));
    expect(cubit.state.mistakes, hasLength(1));
  });
}
