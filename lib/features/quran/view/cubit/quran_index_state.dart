import 'package:equatable/equatable.dart';

import '../../../../core/utils/load_status.dart';
import '../../domain/models/juz.dart';
import '../../domain/models/last_read.dart';
import '../../domain/models/surah.dart';

enum IndexTab { surahs, juz }

class QuranIndexState extends Equatable {
  const QuranIndexState({
    this.status = LoadStatus.initial,
    this.surahs = const [],
    this.juz = const [],
    this.lastRead,
    this.tab = IndexTab.surahs,
  });

  final LoadStatus status;
  final List<Surah> surahs;
  final List<Juz> juz;
  final LastRead? lastRead;
  final IndexTab tab;

  QuranIndexState copyWith({
    LoadStatus? status,
    List<Surah>? surahs,
    List<Juz>? juz,
    LastRead? lastRead,
    IndexTab? tab,
  }) {
    return QuranIndexState(
      status: status ?? this.status,
      surahs: surahs ?? this.surahs,
      juz: juz ?? this.juz,
      lastRead: lastRead ?? this.lastRead,
      tab: tab ?? this.tab,
    );
  }

  @override
  List<Object?> get props => [status, surahs, juz, lastRead, tab];
}
