import 'dart:convert';
import 'dart:isolate';

import 'package:flutter/services.dart';

import '../../../../core/ui/app_assets.dart';
import '../../domain/models/tajweed.dart';

/// Tajweed rules of every ayah, from cpfair/quran-tajweed (CC BY 4.0). Read only
/// when the tajweed page is used, then kept in memory.
class TajweedLocalSource {
  TajweedLocalSource({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  Future<List<List<int>>>? _data;

  /// Rules of the ayah with this 1-based [id].
  Future<List<TajweedRun>> ofAyah(int id) async {
    final flat = (await (_data ??= _load()))[id - 1];
    return [
      for (var i = 0; i < flat.length; i += 3)
        (start: flat[i], end: flat[i] + flat[i + 1], rule: TajweedRule.values[flat[i + 2]]),
    ];
  }

  Future<List<List<int>>> _load() async {
    final raw = await _bundle.loadString(AppAssets.tajweedData, cache: false);
    return Isolate.run(() => [for (final a in jsonDecode(raw) as List) (a as List).cast<int>()]);
  }
}
