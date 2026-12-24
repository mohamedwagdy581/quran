import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../../core/storage/prefs_storage.dart';
import '../../domain/models/reciter.dart';
import '../../domain/repos/recitation_repo.dart';

class RecitationRepoImpl implements RecitationRepo {
  RecitationRepoImpl(this._storage, {required this.rootDir, http.Client? client})
      : _client = client ?? http.Client();

  final PrefsStorage _storage;
  final http.Client _client;

  /// Where downloads live, e.g. the app documents folder.
  final Future<Directory> Function() rootDir;

  static const _reciterKey = 'recitation.reciter';
  static const _surahRepeatKey = 'recitation.surah_repeat';
  static const _autoNextKey = 'recitation.auto_next';
  static const _repeatEachKey = 'recitation.repeat_each';
  static String _downloadsKey(Reciter r) => 'recitation.downloads.${r.id}';
  static const _parallel = 4;

  @override
  Reciter get reciter => Reciter.byId(_storage.getString(_reciterKey));

  @override
  Future<void> setReciter(Reciter reciter) => _storage.setString(_reciterKey, reciter.id);

  @override
  int get surahRepeat => _storage.getInt(_surahRepeatKey) ?? 1;

  @override
  Future<void> setSurahRepeat(int times) => _storage.setInt(_surahRepeatKey, times);

  @override
  bool get autoNext => _storage.getBool(_autoNextKey) ?? false;

  @override
  Future<void> setAutoNext(bool on) => _storage.setBool(_autoNextKey, on);

  @override
  bool get repeatEach => _storage.getBool(_repeatEachKey) ?? false;

  @override
  Future<void> setRepeatEach(bool on) => _storage.setBool(_repeatEachKey, on);

  Future<Directory> _dir(Reciter r) async => Directory('${(await rootDir()).path}/recitations/${r.folder}');

  Future<File> _file(Reciter r, int surah, int ayah) async =>
      File('${(await _dir(r)).path}/${Reciter.fileName(surah, ayah)}');

  @override
  Future<Uri> ayahUri(Reciter reciter, int surah, int ayah) async {
    if (downloadedSurahs(reciter).contains(surah)) {
      final f = await _file(reciter, surah, ayah);
      if (f.existsSync()) return f.uri;
    }
    return reciter.remoteUri(surah, ayah);
  }

  @override
  Set<int> downloadedSurahs(Reciter reciter) {
    final raw = _storage.getJson(_downloadsKey(reciter));
    return raw is List ? raw.whereType<int>().toSet() : <int>{};
  }

  Future<void> _saveDownloaded(Reciter r, Set<int> surahs) =>
      _storage.setJson(_downloadsKey(r), (surahs.toList()..sort()));

  @override
  Future<void> downloadSurah(
    Reciter reciter,
    int surah,
    int ayahCount, {
    void Function(DownloadProgress p)? onProgress,
    bool Function()? isCancelled,
  }) async {
    final dir = await _dir(reciter);
    await dir.create(recursive: true);
    var done = 0;
    var next = 1;
    onProgress?.call((done: 0, total: ayahCount));

    Future<void> worker() async {
      while (next <= ayahCount) {
        if (isCancelled?.call() ?? false) return;
        final ayah = next++;
        final file = await _file(reciter, surah, ayah);
        if (!file.existsSync() || file.lengthSync() == 0) {
          final res = await _client.get(reciter.remoteUri(surah, ayah));
          if (res.statusCode != 200 || res.bodyBytes.isEmpty) {
            throw HttpException('HTTP ${res.statusCode}', uri: reciter.remoteUri(surah, ayah));
          }
          final tmp = File('${file.path}.part');
          await tmp.writeAsBytes(res.bodyBytes, flush: true);
          await tmp.rename(file.path);
        }
        onProgress?.call((done: ++done, total: ayahCount));
      }
    }

    await Future.wait([for (var i = 0; i < _parallel; i++) worker()]);
    if (done == ayahCount) await _saveDownloaded(reciter, {...downloadedSurahs(reciter), surah});
  }

  @override
  Future<void> deleteSurah(Reciter reciter, int surah) async {
    await _saveDownloaded(reciter, downloadedSurahs(reciter)..remove(surah));
    final dir = await _dir(reciter);
    if (!dir.existsSync()) return;
    final prefix = surah.toString().padLeft(3, '0');
    await for (final f in dir.list()) {
      final name = f.uri.pathSegments.last;
      if (f is File && name.startsWith(prefix) && name.length >= 10) await f.delete();
    }
  }

  @override
  Future<int> usedBytes([Reciter? reciter]) async {
    final base = reciter == null ? Directory('${(await rootDir()).path}/recitations') : await _dir(reciter);
    if (!base.existsSync()) return 0;
    var total = 0;
    await for (final f in base.list(recursive: true)) {
      if (f is File) total += await f.length();
    }
    return total;
  }
}
