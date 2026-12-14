import 'package:equatable/equatable.dart';

/// Tasbeeh totals. [today], [rounds] and [perPhrase] belong to [day] only;
/// [total] is all-time.
class SebhaStats extends Equatable {
  const SebhaStats({
    required this.day,
    this.today = 0,
    this.rounds = 0,
    this.total = 0,
    this.perPhrase = const {},
  });

  /// Local calendar day, e.g. `2026-12-14`.
  final String day;
  final int today;
  final int rounds;
  final int total;

  /// Today's count per phrase id.
  final Map<String, int> perPhrase;

  static String dayKey(DateTime t) =>
      '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-'
      '${t.day.toString().padLeft(2, '0')}';

  /// Same stats if [newDay] is still [day]; otherwise the daily counters
  /// start again from zero and only the all-time [total] is kept.
  SebhaStats forDay(String newDay) =>
      newDay == day ? this : SebhaStats(day: newDay, total: total);

  /// Adds one tasbeeh of [phraseId]; [completedRound] adds a round too.
  SebhaStats add(String phraseId, {required bool completedRound}) => SebhaStats(
        day: day,
        today: today + 1,
        rounds: rounds + (completedRound ? 1 : 0),
        total: total + 1,
        perPhrase: {...perPhrase, phraseId: (perPhrase[phraseId] ?? 0) + 1},
      );

  SebhaStats withoutPhrase(String phraseId) => SebhaStats(
        day: day,
        today: today,
        rounds: rounds,
        total: total,
        perPhrase: Map.of(perPhrase)..remove(phraseId),
      );

  @override
  List<Object?> get props => [day, today, rounds, total, perPhrase];
}
