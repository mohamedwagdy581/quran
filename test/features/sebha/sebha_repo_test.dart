import 'package:flutter_test/flutter_test.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/features/sebha/data/repos/sebha_repo_impl.dart';
import 'package:quran/features/sebha/domain/models/sebha_phrase.dart';
import 'package:quran/features/sebha/domain/models/sebha_stats.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<PrefsStorage> _storage([Map<String, Object> values = const {}]) {
  SharedPreferences.setMockInitialValues(values);
  return PrefsStorage.create();
}

void main() {
  final day1 = DateTime(2026, 12, 14, 23, 50);
  final day2 = DateTime(2026, 12, 15, 0, 10);

  test('defaults when nothing is saved', () async {
    final data = SebhaRepoImpl(await _storage(), now: () => day1).load();
    expect(data.customPhrases, isEmpty);
    expect(data.selectedId, SebhaPhrase.builtIns.first.id);
    expect(data.target, 33);
    expect(data.count, 0);
    expect(data.stats, const SebhaStats(day: '2026-12-14'));
  });

  test('saves and reads back selection, progress and custom phrases', () async {
    final storage = await _storage();
    final repo = SebhaRepoImpl(storage, now: () => day1);
    await repo.saveCustomPhrases([SebhaPhrase.custom('c1', 'سبحان الله العظيم')]);
    await repo.saveSelection(phraseId: 'c1', target: 100, count: 7);
    await repo.saveProgress(
      count: 9,
      stats: const SebhaStats(day: '2026-12-14', today: 40, rounds: 1, total: 500, perPhrase: {'c1': 9, 'b0': 31}),
    );

    final data = SebhaRepoImpl(storage, now: () => day1).load();
    expect(data.customPhrases, [SebhaPhrase.custom('c1', 'سبحان الله العظيم')]);
    expect(data.selectedId, 'c1');
    expect(data.target, 100);
    expect(data.count, 9);
    expect(data.stats.today, 40);
    expect(data.stats.rounds, 1);
    expect(data.stats.total, 500);
    expect(data.stats.perPhrase, {'c1': 9, 'b0': 31});
  });

  test('a new day resets daily stats but keeps the all-time total', () async {
    final storage = await _storage();
    await SebhaRepoImpl(storage, now: () => day1).saveProgress(
      count: 5,
      stats: const SebhaStats(day: '2026-12-14', today: 40, rounds: 1, total: 500, perPhrase: {'b0': 40}),
    );

    final data = SebhaRepoImpl(storage, now: () => day2).load();
    expect(data.stats, const SebhaStats(day: '2026-12-15', total: 500));
    expect(data.count, 5);
  });

  test('ignores corrupt or unknown values', () async {
    final data = SebhaRepoImpl(
      await _storage({
        SebhaRepoImpl.kCustom: 'not json',
        SebhaRepoImpl.kSelected: 'c404',
        SebhaRepoImpl.kTarget: 7,
        SebhaRepoImpl.kCount: -3,
        SebhaRepoImpl.kPerPhrase: '[1,2]',
      }),
      now: () => day1,
    ).load();
    expect(data.customPhrases, isEmpty);
    expect(data.selectedId, 'b0');
    expect(data.target, 33);
    expect(data.count, 0);
    expect(data.stats.perPhrase, isEmpty);
  });
}
