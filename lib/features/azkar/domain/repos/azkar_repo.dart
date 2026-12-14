import '../models/asmaa_allah.dart';
import '../models/azkar_category.dart';
import '../models/azkar_collection.dart';
import '../models/category_progress.dart';
import '../models/mobashar.dart';
import '../models/quran_dua.dart';
import '../models/ruqyah.dart';
import '../models/sadaka.dart';
import '../models/zikr.dart';

abstract class AzkarRepo {
  Future<List<AzkarCategory>> getCollection(AzkarCollection collection);

  /// A bundled category id (`morning`) or a Hisn chapter id (`hisn_34`).
  Future<AzkarCategory> getCategory(String id);

  /// Same zikr all day, changes daily; taken from the morning azkar.
  Future<Zikr> zikrOfTheDay();

  Future<List<QuranDua>> getQuranDuas();
  Future<Ruqyah> getRuqyah();
  Future<AsmaaAllah> getAsmaaAllah();
  Future<List<Mobashar>> getMobasharon();
  Future<Sadaka> getSadaka();

  /// Today's progress; a fresh one (all counts left) on a new day.
  CategoryProgress progressOf(AzkarCategory category);

  Future<void> saveProgress(String categoryId, List<int> left);

  Future<void> markDoneToday(String categoryId);
}
