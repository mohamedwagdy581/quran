import 'package:equatable/equatable.dart';

/// A reciter whose ayah-by-ayah recordings are served by everyayah.com.
class Reciter extends Equatable {
  const Reciter({required this.id, required this.name, required this.style, required this.folder});

  final String id;
  final String name;
  final String style;

  /// Folder on everyayah.com: `https://everyayah.com/data/<folder>/SSSAAA.mp3`.
  final String folder;

  static const all = [
    Reciter(id: 'alafasy', name: 'مشاري راشد العفاسي', style: 'مرتل', folder: 'Alafasy_128kbps'),
    Reciter(id: 'abdulbasit', name: 'عبد الباسط عبد الصمد', style: 'مرتل', folder: 'Abdul_Basit_Murattal_192kbps'),
    Reciter(id: 'husary', name: 'محمود خليل الحصري', style: 'مرتل', folder: 'Husary_128kbps'),
    Reciter(id: 'minshawy', name: 'محمد صديق المنشاوي', style: 'مرتل', folder: 'Minshawy_Murattal_128kbps'),
    Reciter(id: 'muaiqly', name: 'ماهر المعيقلي', style: 'مرتل', folder: 'MaherAlMuaiqly128kbps'),
    Reciter(id: 'ghamadi', name: 'سعد الغامدي', style: 'مرتل', folder: 'Ghamadi_40kbps'),
    Reciter(id: 'dossary', name: 'ياسر الدوسري', style: 'مرتل', folder: 'Yasser_Ad-Dussary_128kbps'),
    Reciter(id: 'ajamy', name: 'أحمد بن علي العجمي', style: 'مرتل', folder: 'Ahmed_ibn_Ali_al-Ajamy_128kbps_ketaballah.net'),
  ];

  static Reciter byId(String? id) => all.firstWhere((r) => r.id == id, orElse: () => all.first);

  /// File name of one ayah, e.g. `002255.mp3`.
  static String fileName(int surah, int ayah) =>
      '${surah.toString().padLeft(3, '0')}${ayah.toString().padLeft(3, '0')}.mp3';

  Uri remoteUri(int surah, int ayah) => Uri.parse('https://everyayah.com/data/$folder/${fileName(surah, ayah)}');

  @override
  List<Object?> get props => [id];
}
