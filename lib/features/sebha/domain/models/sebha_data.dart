import 'package:equatable/equatable.dart';

import 'sebha_phrase.dart';
import 'sebha_stats.dart';

/// Everything the tasbeeh screen restores on start.
class SebhaData extends Equatable {
  const SebhaData({
    required this.customPhrases,
    required this.selectedId,
    required this.target,
    required this.count,
    required this.stats,
  });

  final List<SebhaPhrase> customPhrases;
  final String selectedId;

  /// 0 means "no target" (∞).
  final int target;

  /// Current counter on the big button.
  final int count;
  final SebhaStats stats;

  @override
  List<Object?> get props => [customPhrases, selectedId, target, count, stats];
}
