import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Warif speaks to every Arabic reader, so its text is formal Arabic.
/// These words, and verbs with these prefixes, are dialect.
final _dialect = RegExp(
  '(?<![ء-ي])[وف]?('
  'مش|مفيش|اللي|عشان|علشان|ده|دي|دول|كده|لسه|بس|عايز|عايزين|محتاجين|ازاي|إزاي|فين|إيه|ليه|'
  'دلوقتي|النهارده|بكرة|امبارح|الجاي|الجاية|تاني|تانية|التاني|التانية|بتاع|بتاعة|كمان|جوه|شوية|'
  'موبايل|الموبايل|موبايلك|كارت|زرار|الزرار|دوس|شيل|شغالة|دقايق|نتايج|القايمة|الدايرة|الدهب|دهب|'
  'الاتنين|اتنين|التلات|تلات|التلاتة|لأ|أيوه|حاجة|متنساش|إنت|معاه|معاها|لحد|زي|نت|النت|'
  'هي?[تن]?(تحفظ|تمسح|شتغل|ظهر|كون)[ء-ي]*|ب[يت]ت?(حفظ|عد|ظهر|شتغل|حم[ّ]?ل|عرض|فرق|سمع)[ء-ي]*'
  ')(?![ء-ي])',
);

Iterable<String> _text(File f) sync* {
  for (final line in f.readAsLinesSync()) {
    if (line.trimLeft().startsWith('//')) continue;
    for (final m in RegExp('\'((?:[^\'\\\\]|\\\\.)*)\'|"([^"]*)"|>([^<]+)<').allMatches(line)) {
      yield m[1] ?? m[2] ?? m[3]!;
    }
  }
}

void main() {
  test('the app, its widgets and its permission requests are in formal Arabic', () {
    final files = [
      for (final dir in ['lib', 'ios/QuranWidgets', 'android/app/src/main'])
        ...Directory(dir).listSync(recursive: true).whereType<File>().where(
              (f) => RegExp(r'\.(dart|swift|java|kt|xml)$').hasMatch(f.path),
            ),
      File('ios/Runner/Info.plist'),
    ];
    final found = [
      for (final f in files)
        for (final t in _text(f))
          if (_dialect.hasMatch(t)) '${f.path}: $t',
    ];
    expect(files.length, greaterThan(100));
    expect(found, isEmpty, reason: found.join('\n'));
  });

  test('the check knows dialect from formal text', () {
    for (final t in ['الصلاة الجاية', 'لسه ما جاش', 'ومش بيفتي', 'اضغط على الدايرة']) {
      expect(_dialect.hasMatch(t), isTrue, reason: t);
    }
    for (final t in ['الصلاة القادمة', 'لا تنسَ وردك', 'بسم الله', 'المدينة', 'هديه']) {
      expect(_dialect.hasMatch(t), isFalse, reason: t);
    }
  });
}
