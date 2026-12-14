import 'dart:convert';

import 'package:flutter/services.dart';

/// Reads the bundled azkar JSON files once and keeps them decoded.
class AzkarLocalSource {
  AzkarLocalSource({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final Map<String, Future<Object?>> _cache = {};

  static const _dir = 'assets/data';
  static const azkar = '$_dir/azkar.json';
  static const hisn = '$_dir/hisn_almuslim.json';
  static const sections = '$_dir/azkar_sections.json';
  static const quranDuas = '$_dir/quran_duas.json';
  static const ruqyah = '$_dir/ruqyah.json';
  static const asmaaAllah = '$_dir/asmaa_allah.json';
  static const mobasharon = '$_dir/mobasharon.json';
  static const sadaka = '$_dir/sadaka.json';

  Future<Object?> load(String path) => _cache[path] ??= _decode(path);

  Future<Object?> _decode(String path) async {
    try {
      return jsonDecode(await _bundle.loadString(path));
    } catch (_) {
      _cache.remove(path); // allow a retry
      rethrow;
    }
  }
}
