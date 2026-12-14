import '../../../../core/storage/prefs_storage.dart';
import '../../domain/models/sebha_data.dart';
import '../../domain/models/sebha_phrase.dart';
import '../../domain/models/sebha_stats.dart';
import '../../domain/repos/sebha_repo.dart';

class SebhaRepoImpl implements SebhaRepo {
  SebhaRepoImpl(this._storage, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  final PrefsStorage _storage;
  final DateTime Function() _now;

  static const kCustom = 'sebha.custom_phrases';
  static const kSelected = 'sebha.selected_phrase';
  static const kTarget = 'sebha.target';
  static const kCount = 'sebha.count';
  static const kDay = 'sebha.day';
  static const kToday = 'sebha.today';
  static const kRounds = 'sebha.rounds';
  static const kTotal = 'sebha.total';
  static const kPerPhrase = 'sebha.per_phrase';

  @override
  SebhaData load() {
    final custom = <SebhaPhrase>[];
    final rawCustom = _storage.getJson(kCustom);
    if (rawCustom is List) {
      for (final item in rawCustom) {
        final p = SebhaPhrase.fromJson(item);
        if (p != null && custom.every((c) => c.id != p.id)) custom.add(p);
      }
    }

    final ids = {for (final p in [...SebhaPhrase.builtIns, ...custom]) p.id};
    final selected = _storage.getString(kSelected);
    final target = _storage.getInt(kTarget);

    final perPhrase = <String, int>{};
    final rawPer = _storage.getJson(kPerPhrase);
    if (rawPer is Map) {
      rawPer.forEach((k, v) {
        if (k is String && v is int && v > 0) perPhrase[k] = v;
      });
    }
    final saved = SebhaStats(
      day: _storage.getString(kDay) ?? '',
      today: _nonNegative(_storage.getInt(kToday)),
      rounds: _nonNegative(_storage.getInt(kRounds)),
      total: _nonNegative(_storage.getInt(kTotal)),
      perPhrase: perPhrase,
    );

    return SebhaData(
      customPhrases: custom,
      selectedId: ids.contains(selected) ? selected! : SebhaPhrase.builtIns.first.id,
      target: SebhaRepo.targets.contains(target) ? target! : SebhaRepo.defaultTarget,
      count: _nonNegative(_storage.getInt(kCount)),
      stats: saved.forDay(SebhaStats.dayKey(_now())),
    );
  }

  @override
  Future<void> saveSelection({
    required String phraseId,
    required int target,
    required int count,
  }) async {
    await Future.wait([
      _storage.setString(kSelected, phraseId),
      _storage.setInt(kTarget, target),
      _storage.setInt(kCount, count),
    ]);
  }

  @override
  Future<void> saveProgress({required int count, required SebhaStats stats}) async {
    await Future.wait([
      _storage.setInt(kCount, count),
      _storage.setString(kDay, stats.day),
      _storage.setInt(kToday, stats.today),
      _storage.setInt(kRounds, stats.rounds),
      _storage.setInt(kTotal, stats.total),
      _storage.setJson(kPerPhrase, stats.perPhrase),
    ]);
  }

  @override
  Future<void> saveCustomPhrases(List<SebhaPhrase> phrases) =>
      _storage.setJson(kCustom, [for (final p in phrases) p.toJson()]);

  static int _nonNegative(int? v) => v == null || v < 0 ? 0 : v;
}
