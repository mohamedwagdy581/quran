import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../prayer/domain/adhan_planner.dart';
import '../../prayer/domain/prayer_alerts.dart';
import '../../prayer/domain/repos/prayer_repo.dart';
import '../data/seasonal_repo.dart';
import '../domain/fasting_planner.dart';
import '../domain/ramadan_planner.dart';
import '../domain/seasonal_settings.dart';

class SeasonalState extends Equatable {
  const SeasonalState({
    required this.settings,
    required this.hasLocation,
    this.exact = true,
    this.permissionDenied = false,
  });

  final SeasonalSettings settings;

  /// Ramadan reminders come from prayer times, so they need a place.
  final bool hasLocation;

  /// False when Android may deliver reminders late.
  final bool exact;

  /// The last switch-on was refused by the OS.
  final bool permissionDenied;

  SeasonalState copyWith({SeasonalSettings? settings, bool? hasLocation, bool? exact, bool? permissionDenied}) =>
      SeasonalState(
        settings: settings ?? this.settings,
        hasLocation: hasLocation ?? this.hasLocation,
        exact: exact ?? this.exact,
        permissionDenied: permissionDenied ?? this.permissionDenied,
      );

  @override
  List<Object?> get props => [settings, hasLocation, exact, permissionDenied];
}

class SeasonalCubit extends Cubit<SeasonalState> {
  SeasonalCubit(this._repo, this._prayer, this._alerts, this._os)
      : super(SeasonalState(settings: _repo.load(), hasLocation: _prayer.location != null)) {
    load();
  }

  final SeasonalRepo _repo;
  final PrayerRepo _prayer;
  final PrayerAlerts _alerts;
  final AdhanScheduler _os;

  /// Re-reads what other screens may have changed (the location).
  Future<void> load() async {
    final exact = await _os.canScheduleExact();
    if (!isClosed) emit(state.copyWith(hasLocation: _prayer.location != null, exact: exact));
  }

  Future<void> toggleFasting(FastingKind kind, bool on) async {
    if (on && !await _allowed()) return;
    final now = state.settings.fasting;
    await _save(state.settings.copyWith(fasting: on ? {...now, kind} : now.difference({kind})));
  }

  Future<void> setTime(int hour, int minute) => _save(state.settings.copyWith(hour: hour, minute: minute));

  /// Applies [change] to the latest settings, so quick taps don't undo each
  /// other. [on] when it switches a reminder on, which needs permission.
  Future<void> setRamadan(RamadanAlertSettings Function(RamadanAlertSettings r) change, {bool on = false}) async {
    if (on && !await _allowed()) return;
    await _save(state.settings.copyWith(ramadan: change(state.settings.ramadan)));
  }

  /// Opens the exact-alarm permission screen, then reschedules.
  Future<void> allowExact() async {
    await _os.requestExact();
    await load();
    await _alerts.refresh();
  }

  Future<bool> _allowed() async {
    emit(state.copyWith(permissionDenied: false));
    final ok = await _os.requestPermission();
    if (!ok && !isClosed) emit(state.copyWith(permissionDenied: true));
    return ok && !isClosed;
  }

  Future<void> _save(SeasonalSettings s) async {
    emit(state.copyWith(settings: s, permissionDenied: false));
    await _repo.save(s);
    await _alerts.refresh();
  }
}
