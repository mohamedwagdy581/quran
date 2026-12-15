import 'package:flutter_test/flutter_test.dart';
import 'package:quran/features/azkar/data/repos/azkar_repo_impl.dart';
import 'package:quran/features/azkar/domain/models/azkar_collection.dart';

import 'azkar_test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('bundled assets', () {
    late AzkarRepoImpl repo;
    setUp(() async {
      repo = AzkarRepoImpl(
        await mockStorage(),
        now: () => DateTime(2026, 12, 14),
      );
    });

    test('loads the six azkar categories', () async {
      final list = await repo.getCollection(AzkarCollection.muslim);
      expect(list.map((c) => c.id), [
        'morning', 'evening', 'after_prayer', 'mosque', 'sleep', 'wakeup', //
      ]);
      expect(list.every((c) => c.items.isNotEmpty && c.source == null), isTrue);
    });

    test(
      'situational and prophetic sections come from Hisn al-Muslim',
      () async {
        final situational = await repo.getCollection(
          AzkarCollection.situational,
        );
        final prophetic = await repo.getCollection(AzkarCollection.prophetic);
        expect(situational, isNotEmpty);
        expect(prophetic, isNotEmpty);
        for (final c in [...situational, ...prophetic]) {
          expect(c.id, startsWith('hisn_'));
          expect(c.source, 'حصن المسلم');
          expect(c.items, isNotEmpty);
        }
        // Morning/evening (27) is covered by the bundled categories.
        expect(situational.any((c) => c.id == 'hisn_27'), isFalse);
      },
    );

    test(
      'prayer section holds the in-prayer chapters, not in situational',
      () async {
        final prayer = await repo.getCollection(AzkarCollection.prayer);
        final situational = await repo.getCollection(
          AzkarCollection.situational,
        );
        expect(
          prayer.map((c) => c.id),
          containsAll(['hisn_16', 'hisn_22', 'hisn_26', 'hisn_32']),
        );
        expect(prayer.every((c) => c.items.isNotEmpty), isTrue);
        expect(
          situational
              .map((c) => c.id)
              .toSet()
              .intersection(prayer.map((c) => c.id).toSet()),
          isEmpty,
        );
      },
    );

    test('getCategory finds bundled and Hisn chapters', () async {
      expect((await repo.getCategory('sleep')).title, 'أذكار النوم');
      expect((await repo.getCategory('hisn_34')).title, 'دعاء الهم والحزن');
      expect(() => repo.getCategory('nope'), throwsArgumentError);
      expect(() => repo.getCategory('hisn_999'), throwsArgumentError);
    });

    test('Quran duas are verified ayahs', () async {
      final duas = await repo.getQuranDuas();
      expect(duas, isNotEmpty);
      for (final d in duas) {
        expect(d.plain, contains('رب'));
        expect(d.ayahTo, greaterThanOrEqualTo(d.ayah));
        expect(d.text, isNotEmpty);
      }
    });

    test('ruqyah has Quran ayahs and three Hisn chapters', () async {
      final r = await repo.getRuqyah();
      expect(r.quran.first.surah, 1);
      expect(r.quran.map((a) => a.surah), containsAll([112, 113, 114]));
      expect(r.chapters, hasLength(3));
    });

    test('names and mobasharon', () async {
      expect((await repo.getAsmaaAllah()).names, hasLength(99));
      final mob = await repo.getMobasharon();
      expect(mob, hasLength(10));
      expect(mob.every((m) => m.image.startsWith('assets/images/')), isTrue);
    });
  });

  group('progress', () {
    test('is restored on the same day and reset on the next', () async {
      final clock = TestClock(DateTime(2026, 12, 14, 8));
      final storage = await mockStorage();
      final repo = await fakeRepo(clock, storage: storage);
      final morning = await repo.getCategory('morning');

      expect(repo.progressOf(morning).left, [2, 1]);
      await repo.saveProgress('morning', [1, 0]);
      await repo.markDoneToday('morning');

      clock.value = DateTime(2026, 12, 14, 23, 59);
      final again = (await fakeRepo(
        clock,
        storage: storage,
      )).progressOf(morning);
      expect(again.left, [1, 0]);
      expect(again.doneToday, isTrue);

      clock.value = DateTime(2026, 12, 15, 0, 1);
      final tomorrow = repo.progressOf(morning);
      expect(tomorrow.left, [2, 1]);
      expect(tomorrow.doneToday, isFalse);
    });

    test('ignores saved progress whose length no longer matches', () async {
      final clock = TestClock(DateTime(2026, 12, 14));
      final repo = await fakeRepo(clock);
      await repo.saveProgress('morning', [0, 0, 0]);
      expect(repo.progressOf(await repo.getCategory('morning')).left, [2, 1]);
    });

    test('zikr of the day is stable within a day and changes daily', () async {
      final clock = TestClock(DateTime(2026, 1, 1, 6));
      final repo = await fakeRepo(clock);
      final a = await repo.zikrOfTheDay();
      clock.value = DateTime(2026, 1, 1, 22);
      expect(await repo.zikrOfTheDay(), a);
      clock.value = DateTime(2026, 1, 2);
      expect(await repo.zikrOfTheDay(), isNot(a));
    });
  });
}
