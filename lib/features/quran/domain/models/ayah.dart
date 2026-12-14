import 'package:equatable/equatable.dart';

import 'ayah_ref.dart';

class Ayah extends Equatable {
  const Ayah({
    required this.id,
    required this.surahNumber,
    required this.number,
    required this.juz,
    required this.page,
    required this.text,
    required this.plainText,
  });

  /// 1..6236 across the whole Mushaf.
  final int id;
  final int surahNumber;

  /// Ayah number inside its surah (1-based).
  final int number;
  final int juz;

  /// Madinah Mushaf page (1..604).
  final int page;

  /// Glyph text encoded for the Hafs Smart font (includes the ayah-end mark
  /// with its number). Only renders correctly with `AppText.quranFont`.
  final String text;

  /// Plain imla'i Arabic text, for search, copy and share.
  final String plainText;

  AyahRef get ref => AyahRef(surahNumber, number);

  factory Ayah.fromMap(Map<String, dynamic> map) => Ayah(
        id: map['id'] as int,
        surahNumber: map['sura_no'] as int,
        number: map['aya_no'] as int,
        juz: map['jozz'] as int,
        page: map['page'] as int,
        text: (map['aya_text'] as String).trim(),
        plainText: (map['aya_text_emlaey'] as String).trim(),
      );

  @override
  List<Object?> get props => [id];
}
