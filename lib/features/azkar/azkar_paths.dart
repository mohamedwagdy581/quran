import 'domain/models/azkar_collection.dart';

/// Absolute locations of the azkar sub-pages (children of `/azkar`).
abstract final class AzkarPaths {
  static const _root = '/azkar';

  static const list = '$_root/list';
  static const quranDuas = '$_root/quran-duas';
  static const ruqyah = '$_root/ruqyah';
  static const names = '$_root/names';
  static const mobasharon = '$_root/mobasharon';
  static const sadaka = '$_root/sadaka';
  static const settings = '/settings';

  static String category(String id) => '$_root/category/$id';
  static String section(AzkarCollection c) =>
      c == AzkarCollection.muslim ? list : '$_root/section/${c.key}';
  static String mobashar(int index) => '$mobasharon/$index';
}
