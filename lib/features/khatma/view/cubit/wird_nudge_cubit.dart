import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/khatma_repo.dart';
import '../../domain/wird_nudge.dart';
import '../../domain/wird_nudges.dart';

class WirdNudgeState extends Equatable {
  const WirdNudgeState(this.nudge, {this.permissionDenied = false});

  final WirdNudge nudge;

  /// The last enable attempt was refused by the OS.
  final bool permissionDenied;

  @override
  List<Object?> get props => [nudge, permissionDenied];
}

class WirdNudgeCubit extends Cubit<WirdNudgeState> {
  WirdNudgeCubit(this._repo, this._nudges, {required this.requestPermission, required this.makeRoom})
      : super(WirdNudgeState(_repo.nudge));

  final KhatmaRepo _repo;
  final WirdNudges _nudges;
  final Future<bool> Function() requestPermission;

  /// Replans the other dated alerts, which share the limit of iOS.
  final Future<void> Function() makeRoom;

  Future<void> setEnabled(bool on) async {
    emit(WirdNudgeState(_repo.nudge));
    if (on && !await requestPermission()) {
      if (!isClosed) emit(WirdNudgeState(_repo.nudge, permissionDenied: true));
      return;
    }
    await _save(_repo.nudge.copyWith(enabled: on));
    if (on) await makeRoom();
    await _nudges.refresh();
  }

  Future<void> setTime(int hour, int minute) async {
    await _save(_repo.nudge.copyWith(hour: hour, minute: minute));
    await _nudges.refresh();
  }

  Future<void> _save(WirdNudge nudge) async {
    await _repo.saveNudge(nudge);
    if (!isClosed) emit(WirdNudgeState(nudge));
  }
}
