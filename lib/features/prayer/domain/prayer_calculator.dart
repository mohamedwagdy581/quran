import 'dart:math' as math;

import 'package:adhan_dart/adhan_dart.dart' as adhan;

import 'models/calc_settings.dart';
import 'models/prayer.dart';
import 'models/prayer_location.dart';

/// Prayer times and qibla from adhan_dart (Jean Meeus algorithms).
abstract final class PrayerCalculator {
  static adhan.CalculationParameters _params(CalcSettings s) {
    final p = switch (s.method) {
      CalcMethod.egyptian => adhan.CalculationMethodParameters.egyptian(),
      CalcMethod.ummAlQura => adhan.CalculationMethodParameters.ummAlQura(),
      CalcMethod.muslimWorldLeague => adhan.CalculationMethodParameters.muslimWorldLeague(),
      CalcMethod.karachi => adhan.CalculationMethodParameters.karachi(),
      CalcMethod.northAmerica => adhan.CalculationMethodParameters.northAmerica(),
      CalcMethod.dubai => adhan.CalculationMethodParameters.dubai(),
      CalcMethod.kuwait => adhan.CalculationMethodParameters.kuwait(),
      CalcMethod.qatar => adhan.CalculationMethodParameters.qatar(),
      CalcMethod.gulfRegion => adhan.CalculationMethodParameters.gulfRegion(),
      CalcMethod.turkiye => adhan.CalculationMethodParameters.turkiye(),
      CalcMethod.jordan => adhan.CalculationMethodParameters.jordan(),
      CalcMethod.algerian => adhan.CalculationMethodParameters.algerian(),
      CalcMethod.morocco => adhan.CalculationMethodParameters.morocco(),
      CalcMethod.tunisia => adhan.CalculationMethodParameters.tunisia(),
      CalcMethod.france => adhan.CalculationMethodParameters.france(),
      CalcMethod.singapore => adhan.CalculationMethodParameters.singapore(),
      CalcMethod.indonesian => adhan.CalculationMethodParameters.indonesian(),
      CalcMethod.moonsightingCommittee => adhan.CalculationMethodParameters.moonsightingCommittee(),
    };
    p.madhab = s.hanafiAsr ? adhan.Madhab.hanafi : adhan.Madhab.shafi;
    return p;
  }

  /// Times for the local calendar [day] at [loc], converted to local time.
  static DayTimes day(DateTime day, PrayerLocation loc, CalcSettings s) {
    final date = DateTime(day.year, day.month, day.day);
    final t = adhan.PrayerTimes(
      date: date,
      coordinates: adhan.Coordinates(loc.lat, loc.lng),
      calculationParameters: _params(s),
    );
    return DayTimes(date, {
      Prayer.fajr: t.fajr.toLocal(),
      Prayer.sunrise: t.sunrise.toLocal(),
      Prayer.dhuhr: t.dhuhr.toLocal(),
      Prayer.asr: t.asr.toLocal(),
      Prayer.maghrib: t.maghrib.toLocal(),
      Prayer.isha: t.isha.toLocal(),
    });
  }

  /// Next prayer with an adhan after [now] (sunrise is skipped).
  static ({Prayer prayer, DateTime at}) next(DateTime now, PrayerLocation loc, CalcSettings s) {
    for (var d = 0; d < 2; d++) {
      final times = day(now.add(Duration(days: d)), loc, s);
      for (final p in Prayer.values.where((p) => p.hasAdhan)) {
        if (times[p].isAfter(now)) return (prayer: p, at: times[p]);
      }
    }
    final f = day(now.add(const Duration(days: 2)), loc, s);
    return (prayer: Prayer.fajr, at: f[Prayer.fajr]);
  }

  /// Bearing to the Kaaba in degrees from true north.
  static double qibla(PrayerLocation loc) => adhan.Qibla.qibla(adhan.Coordinates(loc.lat, loc.lng));

  /// Great-circle distance to the Kaaba in km.
  static double distanceToMakkahKm(PrayerLocation loc) => distanceKm(loc.lat, loc.lng, 21.4225241, 39.8261818);

  static double distanceKm(double lat1, double lng1, double lat2, double lng2) {
    const r = 6371.0;
    double rad(double d) => d * math.pi / 180;
    final dLat = rad(lat2 - lat1), dLng = rad(lng2 - lng1);
    final a = math.pow(math.sin(dLat / 2), 2) + math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.pow(math.sin(dLng / 2), 2);
    return 2 * r * math.asin(math.sqrt(a));
  }
}
