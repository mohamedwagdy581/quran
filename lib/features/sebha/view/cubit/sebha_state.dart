import 'package:equatable/equatable.dart';

import '../../../../core/utils/load_status.dart';
import '../../domain/models/sebha_phrase.dart';
import '../../domain/models/sebha_stats.dart';
import '../../domain/repos/sebha_repo.dart';

class SebhaState extends Equatable {
  const SebhaState({
    required this.status,
    required this.phrases,
    required this.selectedId,
    required this.target,
    required this.count,
    required this.stats,
  });

  static const initial = SebhaState(
    status: LoadStatus.initial,
    phrases: SebhaPhrase.builtIns,
    selectedId: 'b0',
    target: SebhaRepo.defaultTarget,
    count: 0,
    stats: SebhaStats(day: ''),
  );

  final LoadStatus status;

  /// Built-in phrases first, then the user's own.
  final List<SebhaPhrase> phrases;
  final String selectedId;

  /// 0 means no target.
  final int target;
  final int count;
  final SebhaStats stats;

  SebhaPhrase get selected =>
      phrases.firstWhere((p) => p.id == selectedId, orElse: () => phrases.first);

  bool get hasTarget => target > 0;

  /// Position inside the current round: 1..target, so a just-finished round
  /// shows "33 / 33" with a full ring instead of jumping back to 0.
  int get roundCount {
    if (!hasTarget || count == 0) return 0;
    final r = count % target;
    return r == 0 ? target : r;
  }

  double get progress => hasTarget ? roundCount / target : 0;

  int todayFor(String phraseId) => stats.perPhrase[phraseId] ?? 0;

  bool get hasCustomPhrases => phrases.any((p) => p.isCustom);

  SebhaState copyWith({
    LoadStatus? status,
    List<SebhaPhrase>? phrases,
    String? selectedId,
    int? target,
    int? count,
    SebhaStats? stats,
  }) {
    return SebhaState(
      status: status ?? this.status,
      phrases: phrases ?? this.phrases,
      selectedId: selectedId ?? this.selectedId,
      target: target ?? this.target,
      count: count ?? this.count,
      stats: stats ?? this.stats,
    );
  }

  @override
  List<Object?> get props => [status, phrases, selectedId, target, count, stats];
}
