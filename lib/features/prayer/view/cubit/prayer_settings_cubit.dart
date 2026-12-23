import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/adhan_planner.dart';
import '../../domain/adhan_sound_picker.dart';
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
    this.customSupported = true,
    this.badFile = false,
  });

  final CalcSettings calc;
  final AdhanSettings adhan;

  /// Android may fire alarms at the exact minute.
  final bool exact;
  final bool permissionDenied;

  /// The OS can play a file the user picks.
  final bool customSupported;

  /// The last picked file could not be used.
  final bool badFile;

  /// One-shot flags ([permissionDenied], [badFile]) reset unless given.
  PrayerSettingsState copyWith({
    CalcSettings? calc,
    AdhanSettings? adhan,
    bool permissionDenied = false,
    bool badFile = false,
  }) => PrayerSettingsState(
    calc: calc ?? this.calc,
    adhan: adhan ?? this.adhan,
    exact: exact,
    permissionDenied: permissionDenied,
    customSupported: customSupported,
    badFile: badFile,
  );

  @override
  List<Object?> get props => [calc, adhan, exact, permissionDenied, customSupported, badFile];
}

class PrayerSettingsCubit extends Cubit<PrayerSettingsState> {
  PrayerSettingsCubit(this._repo, this._scheduler, this._alerts, this._sounds)
    : super(const PrayerSettingsState());

  final PrayerRepo _repo;
  final AdhanScheduler _scheduler;
  final PrayerAlerts _alerts;
  final AdhanSoundPicker _sounds;

  Future<void> load() async {
    final exact = await _scheduler.canScheduleExact();
    final custom = await _sounds.isSupported();
    if (!isClosed) {
      emit(
        PrayerSettingsState(calc: _repo.calc, adhan: _repo.adhan, exact: exact, customSupported: custom),
      );
    }
  }

  Future<void> setCalc(CalcSettings c) async {
    await _repo.setCalc(c);
    emit(state.copyWith(calc: c));
    await _alerts.refresh();
  }

  Future<void> setAdhan(AdhanSettings a) async {
    if (a.active &&
        !state.adhan.active &&
        !await _scheduler.requestPermission()) {
      emit(state.copyWith(permissionDenied: true));
      return;
    }
    await _repo.setAdhan(a);
    emit(state.copyWith(adhan: a));
    await _alerts.refresh();
  }

  /// Chooses how prayers are announced; the custom mode asks for a file first.
  Future<void> setMode(AdhanMode mode) async {
    if (mode == AdhanMode.custom && state.adhan.custom == null) return pickCustom();
    await setAdhan(state.adhan.copyWith(mode: mode));
  }

  /// Lets the user pick their own adhan file and switches to it.
  Future<void> pickCustom() async {
    final CustomAdhan? picked;
    try {
      picked = await _sounds.pick();
    } catch (_) {
      if (!isClosed) emit(state.copyWith(badFile: true));
      return;
    }
    if (picked == null || isClosed) return;
    final old = state.adhan.custom;
    await setAdhan(state.adhan.copyWith(mode: AdhanMode.custom, custom: picked));
    if (old != null) await _sounds.delete(old);
  }

  Future<void> preview() => _scheduler.preview(state.adhan);

  /// Android: open the exact-alarm permission screen, then re-check.
  Future<void> allowExact() async {
    await _scheduler.requestExact();
    await load();
    await _alerts.refresh();
  }
}
