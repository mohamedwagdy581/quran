import 'dart:convert';
import 'dart:isolate';

import 'package:flutter/services.dart';

import '../../../../core/ui/app_assets.dart';
import '../../domain/models/ayah.dart';

/// Parsed Mushaf: every ayah plus each surah's name as written in the data.
typedef QuranData = ({List<Ayah> ayahs, Map<int, String> names, Map<int, String> namesEn});

/// Loads the bundled Mushaf once and keeps it in memory.
class QuranLocalSource {
  QuranLocalSource({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  Future<QuranData>? _data;

  /// Parsing runs on a background isolate so the 3.6 MB file never blocks a frame.
  Future<QuranData> load() => _data ??= _load();

  Future<QuranData> _load() async {
    final raw = await _bundle.loadString(AppAssets.quranData, cache: false);
    return Isolate.run(() => parse(raw));
  }

  static QuranData parse(String raw) {
    final list = jsonDecode(raw) as List<dynamic>;
    final ayahs = <Ayah>[];
    final names = <int, String>{}, namesEn = <int, String>{};
    for (final m in list.cast<Map<String, dynamic>>()) {
      final a = Ayah.fromMap(m);
      ayahs.add(a);
      names.putIfAbsent(a.surahNumber, () => (m['sura_name_ar'] as String).trim());
      namesEn.putIfAbsent(a.surahNumber, () => (m['sura_name_en'] as String).trim());
    }
    return (ayahs: ayahs, names: names, namesEn: namesEn);
  }
}
