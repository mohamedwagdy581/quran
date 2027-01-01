import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/khatma_repo.dart';
import '../../domain/khatma_plan.dart';

class KhatmaState extends Equatable {
  const KhatmaState({this.plan, this.today = 1, this.completedCount = 0, this.justFinished = false});

  final KhatmaPlan? plan;

  /// Day number of today in the plan.
  final int today;
  final int completedCount;

  /// The last action completed the khatma (show congratulations once).
  final bool justFinished;

  @override
  List<Object?> get props => [plan, today, completedCount, justFinished];
}

class KhatmaCubit extends Cubit<KhatmaState> {
  KhatmaCubit(this._repo, {DateTime Function()? now, this.onChanged})
      : _now = now ?? DateTime.now,
        super(const KhatmaState());

  final KhatmaRepo _repo;
  final DateTime Function() _now;

  /// Runs after the khatma was saved.
  final Future<void> Function()? onChanged;

  void load() {
    final plan = _repo.load();
    emit(KhatmaState(plan: plan, today: plan?.dayOf(_now()) ?? 1, completedCount: _repo.completedCount));
  }

  Future<void> start(int days) async {
    final plan = KhatmaPlan(days: days, start: KhatmaPlan.dateOnly(_now()));
    await _repo.save(plan);
    load();
    await onChanged?.call();
  }

  Future<void> toggleDay(int day) async {
    final plan = state.plan;
    if (plan == null) return;
    final next = plan.toggled(day, _now());
    final finishedNow = next.finished && !plan.finished;
    await _repo.save(next);
    if (finishedNow) await _repo.addCompleted();
    emit(KhatmaState(
      plan: next,
      today: next.dayOf(_now()),
      completedCount: _repo.completedCount,
      justFinished: finishedNow,
    ));
    await onChanged?.call();
  }

  Future<void> reset() async {
    await _repo.clear();
    load();
    await onChanged?.call();
  }
}
