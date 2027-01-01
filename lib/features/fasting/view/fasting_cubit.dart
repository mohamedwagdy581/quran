import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/fasting_repo.dart';
import '../domain/fasting_log.dart';

class FastingCubit extends Cubit<FastingLog> {
  FastingCubit(this._repo, {DateTime Function()? now})
      : _now = now ?? DateTime.now,
        super(_repo.load());

  final FastingRepo _repo;
  final DateTime Function() _now;

  /// Days to come cannot be marked.
  bool canMark(DateTime day) {
    final n = _now();
    return !DateTime(day.year, day.month, day.day).isAfter(DateTime(n.year, n.month, n.day));
  }

  Future<void> mark(DateTime day, FastMark? mark) async {
    if (canMark(day)) await _save(state.mark(day, mark));
  }

  Future<void> setOlder(int days) => _save(state.withOlder(days));

  Future<void> _save(FastingLog log) async {
    emit(log);
    await _repo.save(log);
  }
}
