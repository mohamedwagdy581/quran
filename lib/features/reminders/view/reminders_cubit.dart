import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/reminders_repo.dart';
import '../domain/reminder.dart';

class RemindersState extends Equatable {
  const RemindersState({this.items = const [], this.permissionDenied = false});

  final List<Reminder> items;

  /// The last enable attempt was refused by the OS.
  final bool permissionDenied;

  @override
  List<Object?> get props => [items, permissionDenied];
}

class RemindersCubit extends Cubit<RemindersState> {
  RemindersCubit(this._repo, this._scheduler) : super(RemindersState(items: _repo.all()));

  final RemindersRepo _repo;
  final ReminderScheduler _scheduler;

  Future<void> setEnabled(ReminderKind kind, bool on) async {
    var r = _repo.get(kind).copyWith(enabled: on);
    if (on && !await _scheduler.requestPermission()) {
      emit(RemindersState(items: _repo.all(), permissionDenied: true));
      return;
    }
    await _repo.save(r);
    on ? await _scheduler.scheduleDaily(r) : await _scheduler.cancel(kind);
    emit(RemindersState(items: _repo.all()));
  }

  Future<void> setTime(ReminderKind kind, int hour, int minute) async {
    final r = _repo.get(kind).copyWith(hour: hour, minute: minute);
    await _repo.save(r);
    if (r.enabled) await _scheduler.scheduleDaily(r);
    emit(RemindersState(items: _repo.all()));
  }
}
