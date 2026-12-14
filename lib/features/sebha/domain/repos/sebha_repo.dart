import '../models/sebha_data.dart';
import '../models/sebha_phrase.dart';
import '../models/sebha_stats.dart';

abstract interface class SebhaRepo {
  /// Targets the user can pick; 0 means no target.
  static const targets = [33, 100, 1000, 0];
  static const defaultTarget = 33;

  /// Reads the saved state. Daily stats are already reset if the saved day
  /// is not today.
  SebhaData load();

  /// Saves the selected phrase, target and current counter.
  Future<void> saveSelection({required String phraseId, required int target, required int count});

  /// Saves the current counter and the stats (called after taps).
  Future<void> saveProgress({required int count, required SebhaStats stats});

  Future<void> saveCustomPhrases(List<SebhaPhrase> phrases);
}
