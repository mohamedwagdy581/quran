import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/adhan_planner.dart';
import '../../domain/models/adhan_settings.dart';
import '../../domain/models/calc_settings.dart';
import '../../domain/models/prayer.dart';
import '../../domain/models/prayer_location.dart';
import '../../domain/prayer_alerts.dart';
import '../../domain/prayer_calculator.dart';
import '../../domain/repos/prayer_repo.dart';

class PrayerHomeState extends Equatable {
  const PrayerHomeState({
    this.location,
    this.calc = const CalcSettings(),
    this.adhan = const AdhanSettings(),
    this.today,
    this.next,
    this.now,
    this.exact = true,
  });

  final PrayerLocation? location;
  final CalcSettings calc;
  final AdhanSettings adhan;
  final DayTimes? today;
  final ({Prayer prayer, DateTime at})? next;
  final DateTime? now;

  /// Android may fire alarms at the exact minute (otherwise up to ~1h late).
  final bool exact;

  Duration get left =>
      next == null || now == null ? Duration.zero : next!.at.difference(now!);

  @override
  List<Object?> get props => [
    location,
    calc,
    adhan,
    today?.date,
    today?.times,
    next,
    now,
    exact,
  ];
}

class PrayerHomeCubit extends Cubit<PrayerHomeState> {
  PrayerHomeCubit(
    this._repo,
    this._alerts, {
    this.scheduler,
    DateTime Function()? now,
    this.tick = const Duration(seconds: 20),
  }) : _now = now ?? DateTime.now,
       super(const PrayerHomeState());

  final PrayerRepo _repo;
  final PrayerAlerts _alerts;

  /// Checks and asks for exact alarms; null means always exact (tests).
  final AdhanScheduler? scheduler;
  bool _exact = true;
  final DateTime Function() _now;

  /// How often the countdown refreshes.
  final Duration tick;
  Timer? _timer;

  void load() {
    _compute();
    _checkExact();
    _timer?.cancel();
    _timer = Timer.periodic(tick, (_) => _compute());
  }

  void _compute() {
    if (isClosed) return;
    final loc = _repo.location;
    final calc = _repo.calc;
    final now = _now();
    emit(
      PrayerHomeState(
        location: loc,
        calc: calc,
        adhan: _repo.adhan,
        now: now,
        today: loc == null ? null : PrayerCalculator.day(now, loc, calc),
        next: loc == null ? null : PrayerCalculator.next(now, loc, calc),
        exact: _exact,
      ),
    );
  }

  Future<void> _checkExact() async {
    final s = scheduler;
    if (s == null) return;
    _exact = await s.canScheduleExact();
    _compute();
  }

  /// Opens the exact-alarm permission screen, then reschedules.
  Future<void> allowExact() async {
    await scheduler?.requestExact();
    await _checkExact();
    await _alerts.refresh();
  }

  /// Bell next to a prayer: turns its adhan on or off.
  Future<void> toggleBell(Prayer p) async {
    final a = _repo.adhan;
    await _repo.setAdhan(
      a.copyWith(perPrayer: {...a.perPrayer, p: !(a.perPrayer[p] ?? true)}),
    );
    _compute();
    await _alerts.refresh();
  }

  /// "Turn on adhan alerts" banner.
  Future<bool> activate(Future<bool> Function() askPermission) async {
    if (!await askPermission()) return false;
    await _repo.setAdhan(_repo.adhan.copyWith(active: true));
    await _checkExact();
    _compute();
    await _alerts.refresh();
    return true;
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
