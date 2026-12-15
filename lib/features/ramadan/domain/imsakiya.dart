import '../../prayer/domain/models/calc_settings.dart';
import '../../prayer/domain/models/prayer.dart';
import '../../prayer/domain/models/prayer_location.dart';
import '../../prayer/domain/prayer_calculator.dart';

/// One day of the Ramadan timetable.
class ImsakiyaDay {
  const ImsakiyaDay({required this.day, required this.date, required this.imsak, required this.fajr, required this.maghrib});

  /// 1..30
  final int day;
  final DateTime date, imsak, fajr, maghrib;
}

abstract final class Imsakiya {
  /// Common practice: stop eating 10 minutes before fajr as a precaution.
  static const imsakBefore = Duration(minutes: 10);

  static List<ImsakiyaDay> build({
    required DateTime start,
    required int days,
    required PrayerLocation location,
    required CalcSettings calc,
  }) => [
        for (var i = 0; i < days; i++)
          () {
            final date = DateTime(start.year, start.month, start.day + i);
            final t = PrayerCalculator.day(date, location, calc);
            return ImsakiyaDay(
              day: i + 1,
              date: date,
              imsak: t[Prayer.fajr].subtract(imsakBefore),
              fajr: t[Prayer.fajr],
              maghrib: t[Prayer.maghrib],
            );
          }(),
      ];
}

/// Supplications shown in Ramadan mode, with their sources.
abstract final class RamadanDuas {
  static const all = [
    (
      title: 'دعاء رؤية الهلال',
      text: 'اللهم أهِلَّه علينا باليُمن والإيمان، والسلامة والإسلام، ربي وربك الله',
      source: 'رواه الترمذي',
    ),
    (
      title: 'دعاء الإفطار',
      text: 'ذهب الظمأ، وابتلت العروق، وثبت الأجر إن شاء الله',
      source: 'رواه أبو داود',
    ),
    (
      title: 'دعاء ليلة القدر',
      text: 'اللهم إنك عفوٌّ تحب العفو فاعفُ عني',
      source: 'رواه الترمذي',
    ),
    (
      title: 'السحور',
      text: 'تسحَّروا فإن في السَّحور بركة',
      source: 'متفق عليه',
    ),
  ];
}
