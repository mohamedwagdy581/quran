import 'package:flutter_test/flutter_test.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/features/khatma/data/khatma_repo.dart';
import 'package:quran/features/khatma/domain/khatma_plan.dart';
import 'package:quran/features/khatma/view/cubit/khatma_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('wirds cover all 604 pages exactly once', () {
    for (final days in KhatmaPlan.choices) {
      final plan = KhatmaPlan(days: days, start: DateTime(2026, 12, 1));
      var expected = 1;
      for (var d = 1; d <= days; d++) {
        final p = plan.pagesOf(d);
        expect(p.from, expected, reason: '$days days, day $d');
        expect(p.to, greaterThanOrEqualTo(p.from));
        expected = p.to + 1;
      }
      expect(expected, 605);
    }
  });

  test('day number, streak and behind', () {
    final plan = KhatmaPlan(days: 30, start: DateTime(2026, 12, 1), done: {1, 2, 4, 5, 6});
    expect(plan.dayOf(DateTime(2026, 12, 1, 23)), 1);
    expect(plan.dayOf(DateTime(2026, 12, 7, 8)), 7);
    expect(plan.streak, 3);
    expect(plan.nextDay, 3);
    expect(plan.behind(DateTime(2026, 12, 7)), 2); // days 3 and 7
  });

  test('json round trip and corrupt data', () {
    final plan = KhatmaPlan(days: 15, start: DateTime(2026, 12, 14), done: {1, 3});
    expect(KhatmaPlan.fromJson(plan.toJson()), plan);
    expect(KhatmaPlan.fromJson({'days': 'x'}), isNull);
    expect(KhatmaPlan.fromJson(null), isNull);
  });

  test('cubit: start, mark all days, completion counted once, reset', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = KhatmaRepo(await PrefsStorage.create());
    final cubit = KhatmaCubit(repo, now: () => DateTime(2026, 12, 14, 10))..load();
    expect(cubit.state.plan, isNull);
    await cubit.start(15);
    expect(cubit.state.plan!.days, 15);
    expect(cubit.state.today, 1);
    for (var d = 1; d <= 15; d++) {
      await cubit.toggleDay(d);
    }
    expect(cubit.state.justFinished, isTrue);
    expect(cubit.state.completedCount, 1);
    await cubit.toggleDay(15);
    await cubit.toggleDay(15);
    expect(cubit.state.completedCount, 2, reason: 'finishing again counts again');
    await cubit.reset();
    expect(cubit.state.plan, isNull);
    expect(cubit.state.completedCount, 2);
  });
}
