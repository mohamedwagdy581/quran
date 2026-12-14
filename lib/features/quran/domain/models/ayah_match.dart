import 'package:equatable/equatable.dart';

import 'ayah.dart';

/// One search hit.
class AyahMatch extends Equatable {
  const AyahMatch({required this.ayah, required this.surahName});

  final Ayah ayah;
  final String surahName;

  @override
  List<Object?> get props => [ayah];
}
