import 'package:equatable/equatable.dart';

/// Calculation methods offered to the user (adhan_dart presets).
enum CalcMethod {
  egyptian('الهيئة المصرية العامة للمساحة'),
  ummAlQura('أم القرى (السعودية)'),
  muslimWorldLeague('رابطة العالم الإسلامي'),
  karachi('جامعة العلوم الإسلامية بكراتشي'),
  northAmerica('أمريكا الشمالية (ISNA)'),
  dubai('دبي'),
  kuwait('الكويت'),
  qatar('قطر'),
  gulfRegion('منطقة الخليج'),
  turkiye('تركيا (ديانت)'),
  jordan('الأردن'),
  algerian('الجزائر'),
  morocco('المغرب'),
  tunisia('تونس'),
  france('فرنسا'),
  singapore('سنغافورة'),
  indonesian('إندونيسيا'),
  moonsightingCommittee('لجنة رؤية الهلال');

  const CalcMethod(this.label);
  final String label;

  /// Sensible default for a device time zone, e.g. Africa/Cairo → Egyptian.
  static CalcMethod forTimeZone(String zone) => switch (zone) {
        'Africa/Cairo' || 'Africa/Khartoum' || 'Asia/Beirut' || 'Asia/Damascus' || 'Asia/Baghdad' || 'Africa/Tripoli' =>
          egyptian,
        'Asia/Riyadh' || 'Asia/Aden' => ummAlQura,
        'Asia/Dubai' || 'Asia/Muscat' => dubai,
        'Asia/Kuwait' => kuwait,
        'Asia/Qatar' || 'Asia/Bahrain' => qatar,
        'Europe/Istanbul' => turkiye,
        'Asia/Amman' => jordan,
        'Africa/Algiers' => algerian,
        'Africa/Casablanca' => morocco,
        'Africa/Tunis' => tunisia,
        'Asia/Karachi' => karachi,
        'Asia/Jakarta' => indonesian,
        'Asia/Singapore' || 'Asia/Kuala_Lumpur' => singapore,
        'Europe/Paris' => france,
        _ when zone.startsWith('America/') => northAmerica,
        _ => muslimWorldLeague,
      };
}

class CalcSettings extends Equatable {
  const CalcSettings({this.method = CalcMethod.egyptian, this.hanafiAsr = false, this.hijriOffset = 0});

  final CalcMethod method;

  /// Hanafi Asr (shadow ×2) instead of the majority (×1).
  final bool hanafiAsr;

  /// Days added to the computed Hijri date (moon sighting differs), −2..+2.
  final int hijriOffset;

  CalcSettings copyWith({CalcMethod? method, bool? hanafiAsr, int? hijriOffset}) => CalcSettings(
        method: method ?? this.method,
        hanafiAsr: hanafiAsr ?? this.hanafiAsr,
        hijriOffset: hijriOffset ?? this.hijriOffset,
      );

  Map<String, Object> toJson() => {'method': method.name, 'hanafi': hanafiAsr, 'hijri': hijriOffset};

  static CalcSettings? fromJson(Object? j) {
    if (j is! Map) return null;
    final m = CalcMethod.values.where((e) => e.name == j['method']).firstOrNull;
    if (m == null) return null;
    final off = j['hijri'];
    return CalcSettings(method: m, hanafiAsr: j['hanafi'] == true, hijriOffset: off is int ? off.clamp(-2, 2) : 0);
  }

  @override
  List<Object?> get props => [method, hanafiAsr, hijriOffset];
}
