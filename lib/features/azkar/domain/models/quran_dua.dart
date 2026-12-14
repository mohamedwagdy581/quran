import 'package:equatable/equatable.dart';

/// One or more consecutive ayahs. [text] is encoded for the HafsSmart font.
class QuranDua extends Equatable {
  const QuranDua({
    required this.surah,
    required this.ayah,
    required this.ayahTo,
    required this.surahName,
    required this.text,
    required this.plain,
  });

  factory QuranDua.fromMap(Map<String, dynamic> m) => QuranDua(
    surah: m['sura'] as int,
    ayah: m['aya'] as int,
    ayahTo: (m['aya_to'] as int?) ?? m['aya'] as int,
    surahName: m['sura_name'] as String,
    text: m['text'] as String,
    plain: m['plain'] as String,
  );

  final int surah;
  final int ayah;
  final int ayahTo;
  final String surahName;
  final String text;

  /// Plain (imla'i) spelling, used for sharing and search.
  final String plain;

  bool get isRange => ayahTo != ayah;

  @override
  List<Object?> get props => [surah, ayah, ayahTo, surahName, text, plain];
}
