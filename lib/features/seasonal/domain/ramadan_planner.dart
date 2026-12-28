import 'package:equatable/equatable.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/utils/arabic_text.dart';
import '../../hijri/domain/hijri_date_service.dart';
import '../../prayer/domain/models/calc_settings.dart';
import '../../prayer/domain/models/prayer.dart';
import '../../prayer/domain/models/prayer_location.dart';
import '../../prayer/domain/prayer_calculator.dart';
import 'seasonal_alert.dart';

/// Which Ramadan reminders are on. Minutes are null when a reminder is off.
class RamadanAlertSettings extends Equatable {
  const RamadanAlertSettings({this.suhoorBefore, this.iftarBefore, this.taraweehAfter, this.lastTen = false});

  static const suhoorChoices = [30, 45, 60, 90];
  static const iftarChoices = [10, 15, 30];
  static const taraweehChoices = [0, 10, 20, 30];

  /// Minutes before fajr, before maghrib and after isha.
  final int? suhoorBefore, iftarBefore, taraweehAfter;

  /// Odd nights of the last ten.
  final bool lastTen;

  bool get anyOn => suhoorBefore != null || iftarBefore != null || taraweehAfter != null || lastTen;

  RamadanAlertSettings copyWith({
    int? Function()? suhoorBefore,
    int? Function()? iftarBefore,
    int? Function()? taraweehAfter,
    bool? lastTen,
  }) =>
      RamadanAlertSettings(
        suhoorBefore: suhoorBefore == null ? this.suhoorBefore : suhoorBefore(),
        iftarBefore: iftarBefore == null ? this.iftarBefore : iftarBefore(),
        taraweehAfter: taraweehAfter == null ? this.taraweehAfter : taraweehAfter(),
        lastTen: lastTen ?? this.lastTen,
      );

  Map<String, Object?> toJson() =>
      {'suhoor': suhoorBefore, 'iftar': iftarBefore, 'taraweeh': taraweehAfter, 'last': lastTen};

  /// Unknown values count as off.
  factory RamadanAlertSettings.fromJson(Object? j) {
    if (j is! Map) return const RamadanAlertSettings();
    int? pick(String key, List<int> choices) => choices.contains(j[key]) ? j[key] as int : null;
    return RamadanAlertSettings(
      suhoorBefore: pick('suhoor', suhoorChoices),
      iftarBefore: pick('iftar', iftarChoices),
      taraweehAfter: pick('taraweeh', taraweehChoices),
      lastTen: j['last'] == true,
    );
  }

  @override
  List<Object?> get props => [suhoorBefore, iftarBefore, taraweehAfter, lastTen];
}

/// Reminders of the current Ramadan, or of the next one when it is over.
abstract final class RamadanPlanner {
  static List<SeasonalAlert> plan({
    required DateTime now,
    required RamadanAlertSettings settings,
    required PrayerLocation? location,
    required CalcSettings calc,
  }) {
    if (location == null || !settings.anyOn) return const [];
    final h = HijriDateService.today(now, offset: calc.hijriOffset);
    final year = h.month > 9 ? h.year + 1 : h.year;
    final first = HijriDateService.gregorianOf(year, 9, 1, offset: calc.hijriOffset);
    final length = HijriDateService.daysInMonth(year, 9);
    final out = <SeasonalAlert>[];
    void add(DateTime at, String title, String body) {
      if (at.isAfter(now)) out.add(SeasonalAlert(at: at, title: title, body: body, route: AppRoutes.ramadan));
    }

    for (var d = 1; d <= length; d++) {
      final day = PrayerCalculator.day(DateTime(first.year, first.month, first.day + d - 1), location, calc);
      // The night of a Hijri day is the evening before it.
      final eve = PrayerCalculator.day(DateTime(first.year, first.month, first.day + d - 2), location, calc);
      final suhoor = settings.suhoorBefore, iftar = settings.iftarBefore, taraweeh = settings.taraweehAfter;
      if (taraweeh != null) {
        add(eve[Prayer.isha].add(Duration(minutes: taraweeh)), 'صلاة التراويح 🌙',
            'ليلة ${ArabicText.digits(d)} رمضان · ${location.name}');
      }
      if (settings.lastTen && d >= 21 && d.isOdd) {
        add(eve[Prayer.isha].add(const Duration(hours: 1)), 'ليلة ${ArabicText.digits(d)} رمضان ✨',
            'من الليالي الوتر في العشر الأواخر — التمس فيها ليلة القدر');
      }
      if (suhoor != null) {
        add(day[Prayer.fajr].subtract(Duration(minutes: suhoor)), 'وقت السحور 🌙',
            'فاضل ${ArabicText.digits(suhoor)} دقيقة على الفجر · ${location.name}');
      }
      if (iftar != null) {
        add(day[Prayer.maghrib].subtract(Duration(minutes: iftar)), 'المغرب قرّب',
            'فاضل ${ArabicText.digits(iftar)} ${iftar == 10 ? 'دقايق' : 'دقيقة'} على الإفطار · ${location.name}');
      }
    }
    return out..sort((a, b) => a.at.compareTo(b.at));
  }
}
