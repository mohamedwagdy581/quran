import 'calc_settings.dart';
import 'prayer_location.dart';

/// Manual fallback when GPS is off or refused.
class City {
  const City(this.name, this.country, this.lat, this.lng, this.method);

  final String name, country;
  final double lat, lng;
  final CalcMethod method;

  PrayerLocation get location => PrayerLocation(lat: lat, lng: lng, name: name);

  static const all = [
    City('القاهرة', 'مصر', 30.0444, 31.2357, CalcMethod.egyptian),
    City('الجيزة', 'مصر', 30.0131, 31.2089, CalcMethod.egyptian),
    City('الإسكندرية', 'مصر', 31.2001, 29.9187, CalcMethod.egyptian),
    City('المنصورة', 'مصر', 31.0409, 31.3785, CalcMethod.egyptian),
    City('طنطا', 'مصر', 30.7865, 31.0004, CalcMethod.egyptian),
    City('أسيوط', 'مصر', 27.1809, 31.1837, CalcMethod.egyptian),
    City('الأقصر', 'مصر', 25.6872, 32.6396, CalcMethod.egyptian),
    City('أسوان', 'مصر', 24.0889, 32.8998, CalcMethod.egyptian),
    City('مكة المكرمة', 'السعودية', 21.3891, 39.8579, CalcMethod.ummAlQura),
    City('المدينة المنورة', 'السعودية', 24.5247, 39.5692, CalcMethod.ummAlQura),
    City('الرياض', 'السعودية', 24.7136, 46.6753, CalcMethod.ummAlQura),
    City('جدة', 'السعودية', 21.4858, 39.1925, CalcMethod.ummAlQura),
    City('الدمام', 'السعودية', 26.4207, 50.0888, CalcMethod.ummAlQura),
    City('دبي', 'الإمارات', 25.2048, 55.2708, CalcMethod.dubai),
    City('أبوظبي', 'الإمارات', 24.4539, 54.3773, CalcMethod.dubai),
    City('الكويت', 'الكويت', 29.3759, 47.9774, CalcMethod.kuwait),
    City('الدوحة', 'قطر', 25.2854, 51.5310, CalcMethod.qatar),
    City('المنامة', 'البحرين', 26.2285, 50.5860, CalcMethod.gulfRegion),
    City('مسقط', 'عُمان', 23.5880, 58.3829, CalcMethod.gulfRegion),
    City('عمّان', 'الأردن', 31.9454, 35.9284, CalcMethod.jordan),
    City('بيروت', 'لبنان', 33.8938, 35.5018, CalcMethod.egyptian),
    City('دمشق', 'سوريا', 33.5138, 36.2765, CalcMethod.egyptian),
    City('القدس', 'فلسطين', 31.7683, 35.2137, CalcMethod.egyptian),
    City('بغداد', 'العراق', 33.3152, 44.3661, CalcMethod.egyptian),
    City('الخرطوم', 'السودان', 15.5007, 32.5599, CalcMethod.egyptian),
    City('طرابلس', 'ليبيا', 32.8872, 13.1913, CalcMethod.egyptian),
    City('تونس', 'تونس', 36.8065, 10.1815, CalcMethod.tunisia),
    City('الجزائر', 'الجزائر', 36.7538, 3.0588, CalcMethod.algerian),
    City('الدار البيضاء', 'المغرب', 33.5731, -7.5898, CalcMethod.morocco),
    City('إسطنبول', 'تركيا', 41.0082, 28.9784, CalcMethod.turkiye),
    City('لندن', 'بريطانيا', 51.5074, -0.1278, CalcMethod.muslimWorldLeague),
    City('باريس', 'فرنسا', 48.8566, 2.3522, CalcMethod.france),
    City('برلين', 'ألمانيا', 52.5200, 13.4050, CalcMethod.muslimWorldLeague),
    City('نيويورك', 'أمريكا', 40.7128, -74.0060, CalcMethod.northAmerica),
    City('تورونتو', 'كندا', 43.6532, -79.3832, CalcMethod.northAmerica),
    City('كراتشي', 'باكستان', 24.8607, 67.0011, CalcMethod.karachi),
    City('كوالالمبور', 'ماليزيا', 3.1390, 101.6869, CalcMethod.singapore),
    City('جاكرتا', 'إندونيسيا', -6.2088, 106.8456, CalcMethod.indonesian),
  ];
}
