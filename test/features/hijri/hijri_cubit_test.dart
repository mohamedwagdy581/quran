import 'package:flutter_test/flutter_test.dart';
import 'package:quran/features/hijri/domain/hijri_date_service.dart';
import 'package:quran/features/hijri/view/cubit/hijri_cubit.dart';

void main() {
  test('starts on today\'s month and navigates across the year boundary', () {
    final cubit = HijriCubit(now: () => DateTime(2026, 12, 15));
    addTearDown(cubit.close);
    expect(cubit.state.today, const HijriDate(year: 1448, month: 7, day: 6));
    expect((cubit.state.month.year, cubit.state.month.month), (1448, 7));
    expect(cubit.state.isCurrentMonth, isTrue);
    expect(cubit.state.occasions.first.occasion.name, 'أول رمضان');

    for (var i = 0; i < 6; i++) {
      cubit.nextMonth();
    }
    expect((cubit.state.month.year, cubit.state.month.month), (1449, 1));
    expect(cubit.state.isCurrentMonth, isFalse);
    expect(cubit.state.month.days.any((d) => d.isToday), isFalse);

    cubit.previousMonth();
    expect((cubit.state.month.year, cubit.state.month.month), (1448, 12));

    cubit.goToToday();
    expect((cubit.state.month.year, cubit.state.month.month), (1448, 7));
    expect(cubit.state.month.days.where((d) => d.isToday).single.day, 6);
  });

  test('offset is applied to today and the grid', () {
    final cubit = HijriCubit(offset: -1, now: () => DateTime(2026, 12, 15));
    addTearDown(cubit.close);
    expect(cubit.state.today.day, 5);
    expect(cubit.state.month.days.first.gregorian, DateTime(2026, 12, 11));
    expect(cubit.state.month.days.where((d) => d.isToday).single.gregorian, DateTime(2026, 12, 15));
  });

  test('refresh picks up a new day', () {
    var now = DateTime(2026, 12, 15, 23);
    final cubit = HijriCubit(now: () => now);
    addTearDown(cubit.close);
    now = DateTime(2026, 12, 16, 0, 1);
    cubit.refresh();
    expect(cubit.state.today.day, 7);
  });
}
