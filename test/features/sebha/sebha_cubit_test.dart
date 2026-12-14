import 'package:flutter_test/flutter_test.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/core/utils/load_status.dart';
import 'package:quran/features/sebha/data/repos/sebha_repo_impl.dart';
import 'package:quran/features/sebha/view/cubit/sebha_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late PrefsStorage storage;
  late DateTime clock;
  DateTime now() => clock;

  Future<SebhaCubit> newCubit({Duration saveDelay = const Duration(milliseconds: 5)}) async {
    final cubit = SebhaCubit(SebhaRepoImpl(storage, now: now), now: now, saveDelay: saveDelay);
    await cubit.load();
    return cubit;
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = await PrefsStorage.create();
    clock = DateTime(2026, 12, 14, 10);
  });

  test('loads defaults', () async {
    final cubit = await newCubit();
    expect(cubit.state.status, LoadStatus.success);
    expect(cubit.state.phrases, hasLength(8));
    expect(cubit.state.selectedId, 'b0');
    expect(cubit.state.target, 33);
    expect(cubit.state.count, 0);
    await cubit.close();
  });

  test('increment updates counter and all stats', () async {
    final cubit = await newCubit();
    for (var i = 0; i < 3; i++) {
      expect(cubit.increment(), isFalse);
    }
    final s = cubit.state;
    expect(s.count, 3);
    expect(s.stats.today, 3);
    expect(s.stats.total, 3);
    expect(s.stats.rounds, 0);
    expect(s.todayFor('b0'), 3);
    expect(s.roundCount, 3);
    expect(s.progress, closeTo(3 / 33, 1e-9));
    await cubit.close();
  });

  test('reaching the target completes a round and keeps counting', () async {
    final cubit = await newCubit();
    final done = [for (var i = 0; i < 34; i++) cubit.increment()];
    expect(done.where((d) => d), hasLength(1));
    expect(done[32], isTrue);
    expect(cubit.state.stats.rounds, 1);
    expect(cubit.state.count, 34);
    expect(cubit.state.roundCount, 1);
    for (var i = 0; i < 32; i++) {
      cubit.increment();
    }
    expect(cubit.state.roundCount, 33);
    expect(cubit.state.progress, 1);
    expect(cubit.state.stats.rounds, 2);
    await cubit.close();
  });

  test('no target never completes a round', () async {
    final cubit = await newCubit();
    await cubit.setTarget(0);
    for (var i = 0; i < 100; i++) {
      expect(cubit.increment(), isFalse);
    }
    expect(cubit.state.stats.rounds, 0);
    expect(cubit.state.progress, 0);
    await cubit.close();
  });

  test('changing target or phrase resets the counter, not the stats', () async {
    final cubit = await newCubit();
    cubit
      ..increment()
      ..increment();
    await cubit.setTarget(100);
    expect(cubit.state.target, 100);
    expect(cubit.state.count, 0);

    cubit.increment();
    await cubit.selectPhrase('b3');
    expect(cubit.state.selectedId, 'b3');
    expect(cubit.state.count, 0);
    cubit.increment();
    expect(cubit.state.todayFor('b0'), 3);
    expect(cubit.state.todayFor('b3'), 1);
    expect(cubit.state.stats.today, 4);

    await cubit.setTarget(7); // not allowed
    expect(cubit.state.target, 100);
    await cubit.selectPhrase('nope');
    expect(cubit.state.selectedId, 'b3');
    await cubit.close();
  });

  test('resetCount clears only the counter', () async {
    final cubit = await newCubit();
    cubit.increment();
    await cubit.resetCount();
    expect(cubit.state.count, 0);
    expect(cubit.state.stats.today, 1);
    await cubit.close();
  });

  test('adds a custom phrase, validates, and deletes it', () async {
    final cubit = await newCubit();
    expect(cubit.validatePhrase('  '), isNotNull);
    expect(cubit.validatePhrase('سبحان الله'), isNotNull);
    expect(await cubit.addCustomPhrase('سبحان الله'), isFalse);

    expect(await cubit.addCustomPhrase('  سبحان الله العظيم '), isTrue);
    final custom = cubit.state.phrases.last;
    expect(custom.isCustom, isTrue);
    expect(custom.text, 'سبحان الله العظيم');
    expect(cubit.state.selectedId, custom.id);
    expect(cubit.state.phrases, hasLength(9));

    cubit.increment();
    await cubit.deleteCustomPhrase(custom.id);
    expect(cubit.state.phrases, hasLength(8));
    expect(cubit.state.selectedId, 'b0');
    expect(cubit.state.count, 0);
    expect(cubit.state.todayFor(custom.id), 0);
    expect(cubit.state.stats.total, 1);

    await cubit.deleteCustomPhrase('b0'); // built-ins can't be deleted
    expect(cubit.state.phrases, hasLength(8));
    await cubit.close();

    final reloaded = await newCubit();
    expect(reloaded.state.phrases, hasLength(8));
    await reloaded.close();
  });

  test('a new day resets today, rounds and per-phrase counts on the next tap', () async {
    final cubit = await newCubit();
    for (var i = 0; i < 33; i++) {
      cubit.increment();
    }
    expect(cubit.state.stats.rounds, 1);

    clock = DateTime(2026, 12, 15, 0, 1);
    cubit.increment();
    final s = cubit.state.stats;
    expect(s.day, '2026-12-15');
    expect(s.today, 1);
    expect(s.rounds, 0);
    expect(s.perPhrase, {'b0': 1});
    expect(s.total, 34);
    await cubit.close();
  });

  test('a new day on startup shows fresh daily stats', () async {
    final cubit = await newCubit();
    cubit.increment();
    await cubit.close();

    clock = DateTime(2026, 12, 16, 8);
    final next = await newCubit();
    expect(next.state.stats.today, 0);
    expect(next.state.stats.total, 1);
    expect(next.state.todayFor('b0'), 0);
    await next.close();
  });

  test('taps are saved after a pause and survive a new cubit', () async {
    final cubit = await newCubit();
    await cubit.setTarget(100);
    await cubit.addCustomPhrase('يا حي يا قيوم');
    for (var i = 0; i < 5; i++) {
      cubit.increment();
    }
    expect(storage.getInt(SebhaRepoImpl.kTotal), isNull, reason: 'not written on every tap');
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(storage.getInt(SebhaRepoImpl.kTotal), 5);

    final reloaded = await newCubit();
    final s = reloaded.state;
    expect(s.target, 100);
    expect(s.selected.text, 'يا حي يا قيوم');
    expect(s.count, 5);
    expect(s.stats.today, 5);
    expect(s.stats.total, 5);
    expect(s.todayFor(s.selectedId), 5);
    await cubit.close();
    await reloaded.close();
  });

  test('close flushes pending taps', () async {
    final cubit = await newCubit(saveDelay: const Duration(hours: 1));
    cubit
      ..increment()
      ..increment();
    await cubit.close();
    expect(storage.getInt(SebhaRepoImpl.kCount), 2);
    expect(storage.getInt(SebhaRepoImpl.kToday), 2);
  });
}
