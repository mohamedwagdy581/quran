import 'package:equatable/equatable.dart';

import 'azkar_category.dart';
import 'quran_dua.dart';

class Ruqyah extends Equatable {
  const Ruqyah({required this.quran, required this.chapters});

  final List<QuranDua> quran;
  final List<AzkarCategory> chapters;

  @override
  List<Object?> get props => [quran, chapters];
}
