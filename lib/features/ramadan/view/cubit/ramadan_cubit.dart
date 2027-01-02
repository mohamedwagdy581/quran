import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../khatma/data/khatma_repo.dart';
import '../../../khatma/domain/khatma_plan.dart';
import '../../../prayer/domain/repos/prayer_repo.dart';
import '../../domain/imsakiya.dart';

/// Hijri facts the Ramadan screen needs, supplied by the Hijri feature.
abstract interface class RamadanCalendar {
  /// Today's Hijri (year, month, day) with the user's offset.
  ({int year, int month, int day}) today(DateTime now);

  /// Gregorian date of 1 Ramadan of [hYear].
  DateTime ramadanStart(int hYear);

  /// 29 or 30.
  int ramadanLength(int hYear);
}

class RamadanState extends Equatable {
  const RamadanState({
    this.loaded = false,
    this.hasLocation = false,
    this.hYear = 0,
    this.inRamadan = false,
    this.todayIndex,
    this.daysToGo = 0,
    this.days = const [],
    this.now,
    this.hasKhatma = false,
  });

  final bool loaded, hasLocation, inRamadan, hasKhatma;
  final int hYear;

  /// Index into [days] of today, while in Ramadan.
  final int? todayIndex;

  /// Days until 1 Ramadan, when not in it.
  final int daysToGo;
  final List<ImsakiyaDay> days;
  final DateTime? now;

  ImsakiyaDay? get today => todayIndex == null ? null : days[todayIndex!];

  /// Next of imsak / iftar today, for the countdown.
  ({String label, DateTime at})? get nextEvent {
    final t = today, n = now;
    if (t == null || n == null) return null;
    if (n.isBefore(t.imsak)) return (label: 'الإمساك', at: t.imsak);
    if (n.isBefore(t.maghrib)) return (label: 'الإفطار', at: t.maghrib);
    final tomorrow = todayIndex! + 1 < days.length ? days[todayIndex! + 1] : null;
    return tomorrow == null ? null : (label: 'نهاية السحور (الإمساك)', at: tomorrow.imsak);
  }

  @override
  List<Object?> get props => [loaded, hasLocation, hYear, inRamadan, todayIndex, daysToGo, days.length, now, hasKhatma];
}

class RamadanCubit extends Cubit<RamadanState> {
  RamadanCubit(this._prayer, this._calendar, this._khatma, {DateTime Function()? now})
      : _now = now ?? DateTime.now,
        super(const RamadanState());

  final PrayerRepo _prayer;
  final RamadanCalendar _calendar;
  final KhatmaRepo _khatma;
  final DateTime Function() _now;
  Timer? _timer;

  /// Loads and keeps the countdown fresh.
  void watch() {
    load();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => load());
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }

  void load() {
    if (isClosed) return;
    final now = _now();
    final h = _calendar.today(now);
    // Before or in Ramadan: this year's. After it: next year's.
    final hYear = h.month > 9 ? h.year + 1 : h.year;
    final start = _calendar.ramadanStart(hYear);
    final length = _calendar.ramadanLength(hYear);
    final loc = _prayer.location;
    final days = loc == null
        ? const <ImsakiyaDay>[]
        : Imsakiya.build(start: start, days: length, location: loc, calc: _prayer.calc);
    final today = DateTime(now.year, now.month, now.day);
    final diff = DateTime(start.year, start.month, start.day).difference(today).inDays;
    final inRamadan = h.month == 9;
    emit(RamadanState(
      loaded: true,
      hasLocation: loc != null,
      hYear: hYear,
      inRamadan: inRamadan,
      todayIndex: inRamadan && days.isNotEmpty ? (h.day - 1).clamp(0, days.length - 1) : null,
      daysToGo: diff < 0 ? 0 : diff,
      days: days,
      now: now,
      hasKhatma: _khatma.load() != null,
    ));
  }

  /// Ramadan khatma: one juz a day for the month.
  Future<void> startKhatma() async {
    final now = _now();
    final start = state.inRamadan ? now : _calendar.ramadanStart(state.hYear);
    final days = state.inRamadan ? state.days.length - (state.todayIndex ?? 0) : state.days.isEmpty ? 30 : state.days.length;
    await _khatma.save(KhatmaPlan(days: days.clamp(1, 30), start: KhatmaPlan.dateOnly(start)));
    load();
  }
}
