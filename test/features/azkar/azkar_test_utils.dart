import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/features/azkar/data/datasources/azkar_local_source.dart';
import 'package:quran/features/azkar/data/repos/azkar_repo_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Serves small in-memory JSON instead of the real assets.
class FakeAzkarBundle extends CachingAssetBundle {
  FakeAzkarBundle(this.files);

  final Map<String, Object> files;

  @override
  Future<ByteData> load(String key) async {
    final data = files[key];
    if (data == null) throw StateError('missing asset $key');
    return ByteData.sublistView(utf8.encode(jsonEncode(data)));
  }
}

const fakeAzkar = [
  {
    'id': 'morning',
    'title': 'أذكار الصباح',
    'items': [
      {'text': 'سبحان الله', 'count': 2},
      {'text': 'الحمد لله', 'count': 1},
    ],
  },
  {
    'id': 'evening',
    'title': 'أذكار المساء',
    'items': [
      {'text': 'الله أكبر', 'count': 1},
    ],
  },
];

/// A mutable clock for day-change tests.
class TestClock {
  TestClock(this.value);

  DateTime value;
  DateTime call() => value;
}

Future<PrefsStorage> mockStorage([Map<String, Object> values = const {}]) {
  SharedPreferences.setMockInitialValues(values);
  return PrefsStorage.create();
}

Future<AzkarRepoImpl> fakeRepo(
  TestClock clock, {
  PrefsStorage? storage,
}) async => AzkarRepoImpl(
  storage ?? await mockStorage(),
  source: AzkarLocalSource(
    bundle: FakeAzkarBundle({AzkarLocalSource.azkar: fakeAzkar}),
  ),
  now: clock.call,
);
