import 'package:flutter_test/flutter_test.dart';
import 'package:quran/core/utils/arabic_text.dart';
import 'package:quran/core/utils/arabic_time.dart';
import 'package:quran/core/utils/relative_time.dart';

void main() {
  test('a counted noun takes the form its number asks for', () {
    expect([for (final n in [0, 1, 2, 3, 10, 11, 99, 100, 101, 103, 115]) ArabicText.days(n)], [
      '٠ أيام', 'يوم', 'يومين', '٣ أيام', '١٠ أيام', '١١ يومًا', '٩٩ يومًا', '١٠٠ يوم', '١٠١ يوم', //
      '١٠٣ أيام', '١١٥ يومًا',
    ]);
  });

  test('time left and time ago', () {
    expect(ArabicTime.left(const Duration(hours: 2, minutes: 5)), 'بعد ساعتين و٥ دقائق');
    expect(ArabicTime.left(const Duration(minutes: 39)), 'بعد ٣٩ دقيقة');
    expect(ArabicTime.left(Duration.zero), 'الآن');
    final now = DateTime(2027, 1, 20);
    expect(RelativeTime.ago(DateTime(2027, 1, 5), now: now), 'قبل ١٥ يومًا');
  });
}
