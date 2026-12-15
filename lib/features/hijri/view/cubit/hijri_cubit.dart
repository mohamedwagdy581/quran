import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/hijri_date_service.dart';
import '../../domain/hijri_month.dart';

class HijriState extends Equatable {
  const HijriState({required this.today, required this.month, required this.occasions});

  final HijriDate today;

  /// The month currently shown in the calendar card.
  final HijriMonth month;

  /// Upcoming occasions, nearest first.
  final List<UpcomingOccasion> occasions;

  bool get isCurrentMonth => month.year == today.year && month.month == today.month;
  bool get canGoBack => !(month.year == HijriDateService.minYear && month.month == 1);
  bool get canGoForward => !(month.year == HijriDateService.maxYear && month.month == 12);

  HijriState copyWith({HijriMonth? month}) => HijriState(today: today, month: month ?? this.month, occasions: occasions);

  @override
  List<Object?> get props => [today, month, occasions];
}

/// Calendar screen state. [offset] is the user's Hijri moon-sighting offset.
class HijriCubit extends Cubit<HijriState> {
  HijriCubit({this.offset = 0, DateTime Function()? now})
      : _now = now ?? DateTime.now,
        super(_initial(offset, (now ?? DateTime.now)()));

  final int offset;
  final DateTime Function() _now;

  static HijriState _initial(int offset, DateTime now) {
    final today = HijriDateService.today(now, offset: offset);
    return HijriState(
      today: today,
      month: HijriMonth.build(today.year, today.month, today: today, offset: offset),
      occasions: HijriDateService.upcomingOccasions(now, offset: offset),
    );
  }

  /// Recomputes "today" (e.g. after the page was left open past midnight).
  void refresh() => emit(_initial(offset, _now()));

  void nextMonth() {
    if (!state.canGoForward) return;
    final m = state.month;
    _show(m.month == 12 ? m.year + 1 : m.year, m.month == 12 ? 1 : m.month + 1);
  }

  void previousMonth() {
    if (!state.canGoBack) return;
    final m = state.month;
    _show(m.month == 1 ? m.year - 1 : m.year, m.month == 1 ? 12 : m.month - 1);
  }

  void goToToday() => _show(state.today.year, state.today.month);

  void _show(int year, int month) =>
      emit(state.copyWith(month: HijriMonth.build(year, month, today: state.today, offset: offset)));
}
