import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/hijri_date_service.dart';

class DateConverterState extends Equatable {
  const DateConverterState({required this.gregorian, required this.hijri, this.toHijri = true});

  /// The same day in both calendars.
  final DateTime gregorian;
  final HijriDate hijri;

  /// Which one the user types: Gregorian (true) or Hijri.
  final bool toHijri;

  @override
  List<Object?> get props => [gregorian, hijri, toHijri];
}

/// Converts any day between the calendars, on plain Umm al-Qura: the user's
/// moon-sighting offset corrects the current month, not a date years ago.
class DateConverterCubit extends Cubit<DateConverterState> {
  DateConverterCubit({DateTime Function()? now}) : super(_of((now ?? DateTime.now)(), true));

  static final firstDay = HijriDateService.gregorianOf(HijriDateService.minYear, 1, 1);
  static final lastDay = HijriDateService.gregorianOf(
      HijriDateService.maxYear, 12, HijriDateService.daysInMonth(HijriDateService.maxYear, 12));

  static DateConverterState _of(DateTime day, bool toHijri) {
    final d = DateTime(day.year, day.month, day.day);
    return DateConverterState(gregorian: d, hijri: HijriDateService.fromGregorian(d), toHijri: toHijri);
  }

  void setDirection(bool toHijri) => emit(_of(state.gregorian, toHijri));

  void setGregorian(DateTime day) => emit(_of(day, state.toHijri));

  /// A [day] past the end of a 29-day month becomes the 29th.
  void setHijri(int year, int month, int day) {
    final d = math.min(day, HijriDateService.daysInMonth(year, month));
    emit(DateConverterState(
      gregorian: HijriDateService.gregorianOf(year, month, d),
      hijri: HijriDate(year: year, month: month, day: d),
      toHijri: state.toHijri,
    ));
  }
}
