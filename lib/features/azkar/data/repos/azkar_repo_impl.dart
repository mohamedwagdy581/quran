import '../../../../core/storage/prefs_storage.dart';
import '../../domain/models/asmaa_allah.dart';
import '../../domain/models/azkar_category.dart';
import '../../domain/models/azkar_collection.dart';
import '../../domain/models/category_progress.dart';
import '../../domain/models/mobashar.dart';
import '../../domain/models/quran_dua.dart';
import '../../domain/models/ruqyah.dart';
import '../../domain/models/sadaka.dart';
import '../../domain/models/zikr.dart';
import '../../domain/repos/azkar_repo.dart';
import '../datasources/azkar_local_source.dart';

typedef _Json = Map<String, dynamic>;

class AzkarRepoImpl implements AzkarRepo {
  AzkarRepoImpl(this._storage, {AzkarLocalSource? source, DateTime Function()? now})
    : _source = source ?? AzkarLocalSource(),
      _now = now ?? DateTime.now;

  final PrefsStorage _storage;
  final AzkarLocalSource _source;
  final DateTime Function() _now;

  static const hisnPrefix = 'hisn_';
  static const hisnSource = 'حصن المسلم';
  static const _kProgress = 'azkar.progress.';

  List<AzkarCategory>? _bundled;
  Map<int, AzkarCategory>? _hisn;

  String get _today {
    final d = _now();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}';
  }

  Future<List<AzkarCategory>> _bundledCategories() async {
    if (_bundled != null) return _bundled!;
    final list = await _source.load(AzkarLocalSource.azkar) as List<dynamic>;
    return _bundled = [
      for (final c in list.cast<_Json>())
        AzkarCategory(
          id: c['id'] as String,
          title: c['title'] as String,
          items: [
            for (final z in (c['items'] as List<dynamic>).cast<_Json>())
              Zikr(text: (z['text'] as String).trim(), count: z['count'] as int),
          ],
        ),
    ];
  }

  Future<Map<int, AzkarCategory>> _hisnChapters() async {
    if (_hisn != null) return _hisn!;
    final list = await _source.load(AzkarLocalSource.hisn) as List<dynamic>;
    return _hisn = {
      for (final c in list.cast<_Json>())
        c['id'] as int: AzkarCategory(
          id: '$hisnPrefix${c['id']}',
          title: c['title'] as String,
          source: hisnSource,
          items: [
            for (final z in (c['items'] as List<dynamic>).cast<_Json>())
              Zikr(text: z['text'] as String, count: z['repeat'] as int),
          ],
        ),
    };
  }

  Future<List<AzkarCategory>> _hisnByIds(List<dynamic> ids) async {
    final chapters = await _hisnChapters();
    return [for (final id in ids.cast<int>()) ?chapters[id]];
  }

  @override
  Future<List<AzkarCategory>> getCollection(AzkarCollection collection) async {
    if (collection == AzkarCollection.muslim) return _bundledCategories();
    final sections = await _source.load(AzkarLocalSource.sections) as _Json;
    return _hisnByIds(sections[collection.key] as List<dynamic>);
  }

  @override
  Future<AzkarCategory> getCategory(String id) async {
    if (id.startsWith(hisnPrefix)) {
      final n = int.tryParse(id.substring(hisnPrefix.length));
      final chapter = (await _hisnChapters())[n];
      if (chapter != null) return chapter;
    } else {
      for (final c in await _bundledCategories()) {
        if (c.id == id) return c;
      }
    }
    throw ArgumentError.value(id, 'id', 'Unknown azkar category');
  }

  @override
  Future<Zikr> zikrOfTheDay() async {
    final items = (await getCategory('morning')).items;
    final now = _now();
    final dayOfYear = DateTime.utc(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime.utc(now.year)).inDays;
    return items[dayOfYear % items.length];
  }

  @override
  Future<List<QuranDua>> getQuranDuas() async {
    final list = await _source.load(AzkarLocalSource.quranDuas) as List<dynamic>;
    return [for (final m in list.cast<_Json>()) QuranDua.fromMap(m)];
  }

  @override
  Future<Ruqyah> getRuqyah() async {
    final m = await _source.load(AzkarLocalSource.ruqyah) as _Json;
    return Ruqyah(
      quran: [for (final a in (m['quran'] as List<dynamic>).cast<_Json>()) QuranDua.fromMap(a)],
      chapters: await _hisnByIds(m['hisn_ids'] as List<dynamic>),
    );
  }

  @override
  Future<AsmaaAllah> getAsmaaAllah() async {
    final m = await _source.load(AzkarLocalSource.asmaaAllah) as _Json;
    return AsmaaAllah(
      intro: m['introduction'] as String,
      names: [
        for (final n in (m['names'] as List<dynamic>).cast<_Json>())
          AllahName(name: n['name'] as String, meaning: n['meaning'] as String),
      ],
    );
  }

  @override
  Future<List<Mobashar>> getMobasharon() async {
    final list = await _source.load(AzkarLocalSource.mobasharon) as List<dynamic>;
    return [
      for (final m in list.cast<_Json>())
        Mobashar(
          name: m['name'] as String,
          life: m['life'] as String,
          burialPlace: m['burial_place'] as String,
          bio: m['bio'] as String,
          image: m['image'] as String,
        ),
    ];
  }

  @override
  Future<Sadaka> getSadaka() async {
    final m = await _source.load(AzkarLocalSource.sadaka) as _Json;
    return Sadaka(verse: m['verse'] as String, names: (m['names'] as List<dynamic>).cast<String>());
  }

  /// Stored as `{date, left, done}`; anything from another day is ignored.
  _Json? _todayEntry(String id) {
    final raw = _storage.getJson('$_kProgress$id');
    if (raw is! _Json || raw['date'] != _today) return null;
    return raw;
  }

  @override
  CategoryProgress progressOf(AzkarCategory category) {
    final entry = _todayEntry(category.id);
    final fresh = [for (final z in category.items) z.count];
    final saved = entry?['left'];
    final left = saved is List && saved.length == fresh.length
        ? [for (var i = 0; i < fresh.length; i++) (saved[i] as num).toInt().clamp(0, fresh[i])]
        : fresh;
    return CategoryProgress(left: left, doneToday: entry?['done'] == true);
  }

  @override
  Future<void> saveProgress(String categoryId, List<int> left) {
    final entry = _todayEntry(categoryId);
    return _storage.setJson('$_kProgress$categoryId', {
      'date': _today,
      'left': left,
      'done': entry?['done'] == true,
    });
  }

  @override
  Future<void> markDoneToday(String categoryId) {
    final entry = _todayEntry(categoryId);
    return _storage.setJson('$_kProgress$categoryId', {
      'date': _today,
      'left': entry?['left'] ?? const <int>[],
      'done': true,
    });
  }
}
