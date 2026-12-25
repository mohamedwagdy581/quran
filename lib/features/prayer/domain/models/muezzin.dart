import 'package:flutter/foundation.dart';

enum MuezzinGroup {
  egypt('قرّاء مصر'),
  makkah('الحرم المكي'),
  madinah('الحرم المدني'),
  aqsa('المسجد الأقصى'),
  others('مؤذنين تانيين'),

  /// Recordings IslamHouse marks as the Fajr adhan.
  fajr('أذان الفجر');

  const MuezzinGroup(this.label);
  final String label;
}

/// One adhan recording from https://islamhouse.com/ar/audios/808260/, used
/// with IslamHouse's written permission: unmodified, naming the muezzin and
/// [source]. The [bundled] one ships in `android/app/src/main/res/raw/`; the
/// rest are downloaded by whoever wants them.
class Muezzin {
  const Muezzin(this.id, this.name, this.group, this.bytes);

  /// Number of the file on IslamHouse.
  final String id;
  final String name;
  final MuezzinGroup group;
  final int bytes;

  static const source = 'IslamHouse.com';
  static const sourceUrl = 'https://islamhouse.com/ar/audios/808260/';

  /// iOS cuts notification sounds at 30 s, and shortening a recording needs
  /// IslamHouse's agreement first.
  static bool get supported => defaultTargetPlatform == TargetPlatform.android;

  bool get isBundled => id == _bundledId;
  bool get isFajr => group == MuezzinGroup.fajr;
  Uri get url => Uri.parse('https://d1.islamhouse.com/data/ar/ih_sounds/chain/Athan/ar_${id}_Athan.mp3');

  /// Raw resource of the bundled recording.
  String get resource => 'adhan_$id';

  static const _bundledId = '008';
  static final bundled = byId(_bundledId)!;

  static Muezzin? byId(String? id) => all.where((m) => m.id == id).firstOrNull;

  static const all = [
    Muezzin('001', 'أحمد عبد الله بصراوي', MuezzinGroup.makkah, 2169667),
    Muezzin('002', 'توفيق عبد الحفيظ خوج', MuezzinGroup.makkah, 4612039),
    Muezzin('003', 'حسان رشاد زبيدي', MuezzinGroup.makkah, 4347469),
    Muezzin('004', 'حسن أحمد شحات', MuezzinGroup.makkah, 3688558),
    Muezzin('005', 'عبد العزيز أسعد ريس', MuezzinGroup.makkah, 3097355),
    Muezzin('006', 'عبد الله أسعد ريس', MuezzinGroup.makkah, 3193903),
    Muezzin('007', 'عبد الملك بن عبد الرحمن ملا', MuezzinGroup.makkah, 2358194),
    Muezzin('008', 'علي بن أحمد ملا', MuezzinGroup.makkah, 3282333),
    Muezzin('009', 'غازي السعدون', MuezzinGroup.makkah, 3530102),
    Muezzin('010', 'فاروق عبد الرحمن حضراوي', MuezzinGroup.makkah, 2989495),
    Muezzin('011', 'فيصل بن عبد الملك النعمان', MuezzinGroup.makkah, 4904793),
    Muezzin('012', 'ماجد إبراهيم العباس', MuezzinGroup.makkah, 4512982),
    Muezzin('013', 'محمد خليل رمل', MuezzinGroup.makkah, 4857799),
    Muezzin('014', 'محمد سراج معروف', MuezzinGroup.makkah, 3840277),
    Muezzin('015', 'محمد علي شاكر', MuezzinGroup.makkah, 4082275),
    Muezzin('016', 'نايف صالح فيده', MuezzinGroup.makkah, 2223708),
    Muezzin('017', 'حسين رجب', MuezzinGroup.madinah, 2237609),
    Muezzin('018', 'حسين عفيفي', MuezzinGroup.madinah, 3617885),
    Muezzin('019', 'سامي ديولي', MuezzinGroup.madinah, 3108311),
    Muezzin('020', 'عبد المجيد السريحي', MuezzinGroup.fajr, 4699761),
    Muezzin('021', 'عمر يوسف كمال', MuezzinGroup.madinah, 2282663),
    Muezzin('022', 'كامل صالح نجدي', MuezzinGroup.madinah, 1651730),
    Muezzin('023', 'ناجي قزاز', MuezzinGroup.aqsa, 417155),
    Muezzin('024', 'أحمد النفيس', MuezzinGroup.others, 3453386),
    Muezzin('025', 'حمد الدغريري', MuezzinGroup.others, 3064912),
    Muezzin('026', 'زهير الهمداني', MuezzinGroup.others, 3529234),
    Muezzin('027', 'ماجد الزامل', MuezzinGroup.others, 2469321),
    Muezzin('028', 'محمود الشيمي', MuezzinGroup.others, 2572882),
    Muezzin('029', 'وديع حمادي اليمني', MuezzinGroup.others, 3247723),
    Muezzin('030', 'يوسف قبلان', MuezzinGroup.others, 4044819),
    Muezzin('031', 'عبد الباسط عبد الصمد', MuezzinGroup.egypt, 3436010),
    Muezzin('032', 'كامل يوسف البهتيمي', MuezzinGroup.egypt, 3028342),
    Muezzin('033', 'محمد رفعت', MuezzinGroup.egypt, 1283553),
    Muezzin('034', 'محمد صديق المنشاوي', MuezzinGroup.egypt, 3740578),
    Muezzin('035', 'محمود خليل الحصري', MuezzinGroup.egypt, 2106063),
    Muezzin('036', 'محمود عبد الحكم', MuezzinGroup.egypt, 2981530),
    Muezzin('037', 'محمود علي البنا', MuezzinGroup.egypt, 353363),
    Muezzin('038', 'مشاري راشد العفاسي', MuezzinGroup.others, 2382140),
    Muezzin('039', 'مشاري راشد العفاسي (١)', MuezzinGroup.fajr, 2744092),
    Muezzin('040', 'مشاري راشد العفاسي (٢)', MuezzinGroup.fajr, 4269715),
    Muezzin('041', 'مصطفى إسماعيل', MuezzinGroup.egypt, 782925),
  ];
}
