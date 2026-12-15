import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/adhan_planner.dart';
import '../../domain/models/adhan_settings.dart';
import '../../domain/models/calc_settings.dart';
import '../../domain/prayer_alerts.dart';
import '../../domain/repos/prayer_repo.dart';

class PrayerSettingsState extends Equatable {
  const PrayerSettingsState({
    this.calc = const CalcSettings(),
    this.adhan = const AdhanSettings(),
    this.exact = true,
    this.permissionDenied = false,
  });

  final CalcSettings calc;
  final AdhanSettings adhan;

  /// Android may fire alarms at the exact minute.
  final bool exact;
  final bool permissionDenied;

  @override
  List<Object?> get props => [calc, adhan, exact, permissionDenied];
}

class PrayerSettingsCubit extends Cubit<PrayerSettingsState> {
  PrayerSettingsCubit(this._repo, this._scheduler, this._alerts)
    : super(const PrayerSettingsState());

  final PrayerRepo _repo;
  final AdhanScheduler _scheduler;
  final PrayerAlerts _alerts;

  Future<void> load() async {
    final exact = await _scheduler.canScheduleExact();
    if (!isClosed) {
      emit(
        PrayerSettingsState(calc: _repo.calc, adhan: _repo.adhan, exact: exact),
      );
    }
  }

  Future<void> setCalc(CalcSettings c) async {
    await _repo.setCalc(c);
    emit(PrayerSettingsState(calc: c, adhan: state.adhan, exact: state.exact));
    await _alerts.refresh();
  }

  Future<void> setAdhan(AdhanSettings a) async {
    if (a.active &&
        !state.adhan.active &&
        !await _scheduler.requestPermission()) {
      emit(
        PrayerSettingsState(
          calc: state.calc,
          adhan: state.adhan,
          exact: state.exact,
          permissionDenied: true,
        ),
      );
      return;
    }
    await _repo.setAdhan(a);
    emit(PrayerSettingsState(calc: state.calc, adhan: a, exact: state.exact));
    await _alerts.refresh();
  }

  /// Android: open the exact-alarm permission screen, then re-check.
  Future<void> allowExact() async {
    await _scheduler.requestExact();
    await load();
    await _alerts.refresh();
  }
}
