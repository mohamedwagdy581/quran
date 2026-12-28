import 'package:flutter_test/flutter_test.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/features/reminders/data/reminders_repo.dart';
import 'package:quran/features/reminders/domain/reminder.dart';
import 'package:quran/features/reminders/view/reminders_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeScheduler implements ReminderScheduler {
  bool allow = true;
  final scheduled = <ReminderKind, Reminder>{};
  @override
  Future<bool> requestPermission() async => allow;
  @override
  Future<void> scheduleDaily(Reminder r) async => scheduled[r.kind] = r;
  @override
  Future<void> cancel(ReminderKind kind) async => scheduled.remove(kind);
}

void main() {
  late RemindersRepo repo;
  late FakeScheduler scheduler;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    repo = RemindersRepo(await PrefsStorage.create());
    scheduler = FakeScheduler();
  });

  test('all off by default with sensible times', () {
    final cubit = RemindersCubit(repo, scheduler);
    expect(cubit.state.items.every((r) => !r.enabled), isTrue);
    expect(repo.get(ReminderKind.morning).hour, 6);
  });

  test('enable schedules, time change reschedules, disable cancels', () async {
    final cubit = RemindersCubit(repo, scheduler);
    await cubit.setEnabled(ReminderKind.wird, true);
    expect(scheduler.scheduled[ReminderKind.wird]!.hour, 21);
    await cubit.setTime(ReminderKind.wird, 5, 15);
    expect(scheduler.scheduled[ReminderKind.wird]!.minute, 15);
    expect(repo.get(ReminderKind.wird).hour, 5);
    await cubit.setEnabled(ReminderKind.wird, false);
    expect(scheduler.scheduled, isEmpty);
  });

  test('time change on a disabled reminder does not schedule', () async {
    await RemindersCubit(repo, scheduler).setTime(ReminderKind.evening, 18, 0);
    expect(scheduler.scheduled, isEmpty);
  });

  test('permission refused keeps it off and tells the UI', () async {
    scheduler.allow = false;
    final cubit = RemindersCubit(repo, scheduler);
    await cubit.setEnabled(ReminderKind.morning, true);
    expect(cubit.state.permissionDenied, isTrue);
    expect(repo.get(ReminderKind.morning).enabled, isFalse);
    expect(scheduler.scheduled, isEmpty);
  });

  test('launch reschedules only the enabled reminders', () async {
    await RemindersCubit(repo, scheduler).setEnabled(ReminderKind.morning, true);
    scheduler.scheduled.clear();
    await rescheduleReminders(ReminderKind.values.map(repo.get), scheduler);
    expect(scheduler.scheduled.keys, [ReminderKind.morning]);
  });

  test('Al-Kahf is a Friday reminder', () {
    expect(ReminderKind.kahf.weekdays, [DateTime.friday]);
    expect(ReminderKind.kahf.ids, [50]);
    expect(repo.get(ReminderKind.kahf).hour, 10);
  });
}
