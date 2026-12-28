import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  // The app is right to left and Flutter mirrors the chevrons there, so
  // `chevron_right` is the one that points onward, to the left.
  test('rows that open a screen point away from their text', () {
    final wrong = [
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart') && f.readAsStringSync().contains('trailing: const Icon(Icons.chevron_left)')) f.path,
    ];
    expect(wrong, isEmpty);
  });
}
