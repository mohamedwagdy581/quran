import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../../core/ui/app_assets.dart';

/// Line breaks of the printed Madinah mushaf, built by `tool/mushaf_lines`.
class MushafLinesSource {
  MushafLinesSource({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  Future<List<List<int>>>? _data;

  /// Lines of [page] (1..604), as `MushafLine.layOut` reads them.
  Future<List<int>> ofPage(int page) async => (await (_data ??= _load()))[page - 1];

  Future<List<List<int>>> _load() async {
    final raw = await _bundle.loadString(AppAssets.mushafLines, cache: false);
    return [for (final p in jsonDecode(raw) as List) (p as List).cast<int>()];
  }
}
