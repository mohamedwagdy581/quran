import 'package:flutter_test/flutter_test.dart';
import 'package:quran/core/utils/load_status.dart';
import 'package:quran/features/azkar/domain/models/azkar_collection.dart';
import 'package:quran/features/azkar/view/cubit/azkar_content_cubit.dart';
import 'package:quran/features/azkar/view/cubit/azkar_home_cubit.dart';
import 'package:quran/features/azkar/view/cubit/chapter_list_cubit.dart';
import 'package:quran/features/azkar/view/cubit/zikr_reader_cubit.dart';

import 'azkar_test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ZikrReaderCubit', () {
    test('tap decrements, stops at zero and completes the category', () async {
      final clock = TestClock(DateTime(2026, 12, 14));
      final cubit = ZikrReaderCubit(await fakeRepo(clock), 'morning');
      await cubit.load();
      expect(cubit.state.status, LoadStatus.success);
      expect(cubit.state.left, [2, 1]);

      await cubit.tap(0);
      expect(cubit.state.left, [1, 1]);
      expect(cubit.state.done, 0);

      await cubit.tap(1);
      await cubit.tap(1); // already 0: ignored
      expect(cubit.state.left, [1, 0]);
      expect(cubit.state.isComplete, isFalse);
      expect(cubit.state.doneToday, isFalse);

      await cubit.tap(0);
      expect(cubit.state.isComplete, isTrue);
      expect(cubit.state.doneToday, isTrue);
    });

    test('reset restores counts but keeps done-today', () async {
      final clock = TestClock(DateTime(2026, 12, 14));
      final cubit = ZikrReaderCubit(await fakeRepo(clock), 'evening');
      await cubit.load();
      await cubit.tap(0);
      expect(cubit.state.doneToday, isTrue);

      await cubit.reset();
      expect(cubit.state.left, [1]);
      expect(cubit.state.done, 0);
      expect(cubit.state.doneToday, isTrue);
    });

    test(
      'progress survives a reload the same day and resets the next day',
      () async {
        final clock = TestClock(DateTime(2026, 12, 14, 7));
        final storage = await mockStorage();
        final first = ZikrReaderCubit(
          await fakeRepo(clock, storage: storage),
          'morning',
        );
        await first.load();
        await first.tap(0);
        await first.tap(0);
        await first.tap(1);

        final sameDay = ZikrReaderCubit(
          await fakeRepo(clock, storage: storage),
          'morning',
        );
        await sameDay.load();
        expect(sameDay.state.left, [0, 0]);
        expect(sameDay.state.doneToday, isTrue);

        clock.value = DateTime(2026, 12, 15, 7);
        final nextDay = ZikrReaderCubit(
          await fakeRepo(clock, storage: storage),
          'morning',
        );
        await nextDay.load();
        expect(nextDay.state.left, [2, 1]);
        expect(nextDay.state.doneToday, isFalse);
      },
    );

    test('unknown category fails', () async {
      final cubit = ZikrReaderCubit(
        await fakeRepo(TestClock(DateTime(2026))),
        'x',
      );
      await cubit.load();
      expect(cubit.state.status, LoadStatus.failure);
      expect(cubit.state.error, isNotNull);
    });
  });

  group('AzkarHomeCubit', () {
    test(
      'summarises morning/evening progress and picks a zikr of the day',
      () async {
        final clock = TestClock(DateTime(2026, 12, 14));
        final repo = await fakeRepo(clock);
        await repo.saveProgress('morning', [0, 1]);
        await repo.saveProgress('evening', [0]);
        await repo.markDoneToday('evening');

        final cubit = AzkarHomeCubit(repo);
        await cubit.load();
        final s = cubit.state;
        expect(s.status, LoadStatus.success);
        expect(s.categoriesCount, 2);
        expect(s.today.map((t) => t.id), ['morning', 'evening']);
        expect(s.today[0].done, 1);
        expect(s.today[0].total, 2);
        expect(s.today[0].doneToday, isFalse);
        expect(s.today[1].doneToday, isTrue);
        expect(s.zikrOfDay, isNotNull);

        clock.value = DateTime(2026, 12, 15);
        await cubit.load();
        expect(
          cubit.state.today.every((t) => !t.doneToday && t.done == 0),
          isTrue,
        );
      },
    );
  });

  group('ChapterListCubit', () {
    test('searches titles and text ignoring diacritics', () async {
      final cubit = ChapterListCubit(
        await fakeRepo(TestClock(DateTime(2026))),
        AzkarCollection.muslim,
      );
      await cubit.load();
      expect(cubit.state.visible, hasLength(2));

      cubit.search('المساء');
      expect(cubit.state.visible.map((c) => c.id), ['evening']);

      cubit.search('سُبْحَانَ');
      expect(cubit.state.visible.map((c) => c.id), ['morning']);

      cubit.search('');
      expect(cubit.state.visible, hasLength(2));
    });
  });

  group('AzkarContentCubit', () {
    test('loads data or reports failure', () async {
      final ok = AzkarContentCubit<int>(() async => 42);
      await ok.load();
      expect(ok.state.status, LoadStatus.success);
      expect(ok.state.data, 42);

      final bad = AzkarContentCubit<int>(() async => throw StateError('x'));
      await bad.load();
      expect(bad.state.status, LoadStatus.failure);
    });
  });
}
