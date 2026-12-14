import 'package:equatable/equatable.dart';

/// Where a juz starts.
class Juz extends Equatable {
  const Juz({
    required this.number,
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
    required this.page,
    required this.openingText,
  });

  final int number;
  final int surahNumber;
  final String surahName;
  final int ayahNumber;
  final int page;

  /// First words of the juz (plain text), as a recognisable label.
  final String openingText;

  @override
  List<Object?> get props => [number];
}
