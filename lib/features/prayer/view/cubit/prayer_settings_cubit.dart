import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/adhan_planner.dart';
import '../../domain/adhan_sound_picker.dart';
import '../../domain/models/adhan_settings.dart';
import '../../domain/models/calc_settings.dart';
import '../../domain/models/muezzin.dart';
import '../../domain/muezzin_sounds.dart';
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
    this.progress = const {},
    this.listening,
    this.soundFailed = false,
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

  /// Muezzin id → fraction done, for downloads in progress.
  final Map<String, double> progress;

  /// Id of the muezzin being listened to.
  final String? listening;

  /// The last download or listen failed (usually no internet).
  final bool soundFailed;

  /// One-shot flags ([permissionDenied], [badFile], [soundFailed]) reset
  /// unless given.
  PrayerSettingsState copyWith({
    CalcSettings? calc,
    AdhanSettings? adhan,
    bool permissionDenied = false,
    bool badFile = false,
    Map<String, double>? progress,
    String? Function()? listening,
    bool soundFailed = false,
  }) => PrayerSettingsState(
    calc: calc ?? this.calc,
    adhan: adhan ?? this.adhan,
    exact: exact,
    permissionDenied: permissionDenied,
    customSupported: customSupported,
    badFile: badFile,
    progress: progress ?? this.progress,
    listening: listening != null ? listening() : this.listening,
    soundFailed: soundFailed,
  );

  @override
  List<Object?> get props => [calc, adhan, exact, permissionDenied, customSupported, badFile, progress, listening, soundFailed];
}

class PrayerSettingsCubit extends Cubit<PrayerSettingsState> {
  PrayerSettingsCubit(this._repo, this._scheduler, this._alerts, this._sounds, this._muezzins)
    : super(const PrayerSettingsState());

  final PrayerRepo _repo;
  final AdhanScheduler _scheduler;
  final PrayerAlerts _alerts;
  final AdhanSoundPicker _sounds;
  final MuezzinSounds _muezzins;

  Future<void> load() async {
    final exact = await _scheduler.canScheduleExact();
    final custom = await _sounds.isSupported();
    if (!isClosed) {
      emit(
        PrayerSettingsState(
          calc: _repo.calc,
          adhan: _repo.adhan,
          exact: exact,
          customSupported: custom,
          progress: state.progress,
          listening: state.listening,
        ),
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

  /// Chooses who calls the adhan, or only the Fajr one. Null = the default:
  /// the bundled muezzin, or for Fajr the same as the other prayers.
  /// Downloads the recording first when needed.
  Future<void> selectMuezzin(Muezzin? m, {bool fajr = false}) async {
    AdhanSettings choose(AdhanSettings a) =>
        fajr ? a.copyWith(fajrMuezzinId: () => m?.id) : a.copyWith(muezzinId: () => m?.id);
    if (m == null || state.adhan.isAvailable(m)) return setAdhan(choose(state.adhan));
    if (state.progress.containsKey(m.id)) return;

    final before = _repo.adhan;
    emit(state.copyWith(progress: {...state.progress, m.id: 0}));
    String? sound;
    try {
      sound = await _muezzins.download(m, onProgress: (p) {
        // Whole percents are enough for the ring.
        if (isClosed || p - (state.progress[m.id] ?? 0) < .01) return;
        emit(state.copyWith(progress: {...state.progress, m.id: p}));
      });
    } catch (_) {
      // Reported below.
    }
    if (!isClosed) {
      emit(state.copyWith(progress: {...state.progress}..remove(m.id), soundFailed: sound == null));
    }
    if (sound == null) return;
    // Saved even if the user left the page. A choice made meanwhile stays.
    var a = _repo.adhan;
    a = a.copyWith(downloads: {...a.downloads, m.id: sound});
    final unchanged = fajr ? a.fajrMuezzinId == before.fajrMuezzinId : a.muezzinId == before.muezzinId;
    if (unchanged) a = choose(a);
    await _repo.setAdhan(a);
    if (!isClosed) emit(state.copyWith(adhan: a));
    await _alerts.refresh();
  }

  Future<void> deleteMuezzin(Muezzin m) async {
    final sound = state.adhan.downloads[m.id];
    if (sound == null) return;
    if (state.listening == m.id) await _muezzins.stop();
    await setAdhan(state.adhan.withoutDownload(m.id));
    await _muezzins.delete(sound);
  }

  /// Plays [m] inside the app, or stops it.
  Future<void> toggleListen(Muezzin m) async {
    if (state.listening == m.id) return _muezzins.stop();
    emit(state.copyWith(listening: () => m.id));
    var failed = false;
    try {
      await _muezzins.listen(m, state.adhan);
    } catch (_) {
      failed = true;
    }
    // Another one may have started in the meantime.
    if (!isClosed && state.listening == m.id) emit(state.copyWith(listening: () => null, soundFailed: failed));
  }

  Future<void> stopListening() async {
    if (state.listening != null) await _muezzins.stop();
  }

  @override
  Future<void> close() async {
    await stopListening();
    return super.close();
  }

  Future<void> preview() => _scheduler.preview(state.adhan);

  /// Android: open the exact-alarm permission screen, then re-check.
  Future<void> allowExact() async {
    await _scheduler.requestExact();
    await load();
    await _alerts.refresh();
  }
}
