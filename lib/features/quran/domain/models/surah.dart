import 'package:equatable/equatable.dart';

class Surah extends Equatable {
  const Surah({
    required this.number,
    required this.nameAr,
    required this.nameEn,
    required this.ayahCount,
    required this.startPage,
    required this.juz,
    required this.isMeccan,
  });

  final int number;
  final String nameAr;
  final String nameEn;
  final int ayahCount;
  final int startPage;
  final int juz;

  /// Revelation place as printed in the Madinah Mushaf headers.
  final bool isMeccan;

  /// Every surah opens with the basmala except Al-Fatiha (where it is ayah 1)
  /// and At-Tawbah.
  bool get showsBasmala => number != 1 && number != 9;

  @override
  List<Object?> get props => [number];
}
