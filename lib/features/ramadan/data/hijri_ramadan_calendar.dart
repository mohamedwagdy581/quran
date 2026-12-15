import '../../hijri/domain/hijri_date_service.dart';
import '../../prayer/domain/repos/prayer_repo.dart';
import '../view/cubit/ramadan_cubit.dart';

/// [RamadanCalendar] on Umm al-Qura tables plus the user's moon-sighting offset.
class HijriRamadanCalendar implements RamadanCalendar {
  HijriRamadanCalendar(this._prayer);

  final PrayerRepo _prayer;

  int get _offset => _prayer.calc.hijriOffset;

  @override
  ({int year, int month, int day}) today(DateTime now) {
    final h = HijriDateService.today(now, offset: _offset);
    return (year: h.year, month: h.month, day: h.day);
  }

  @override
  DateTime ramadanStart(int hYear) => HijriDateService.gregorianOf(hYear, 9, 1, offset: _offset);

  @override
  int ramadanLength(int hYear) => HijriDateService.daysInMonth(hYear, 9);
}
