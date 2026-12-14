import 'package:flutter_test/flutter_test.dart';
import 'package:quran/core/utils/arabic_text.dart';

void main() {
  group('ArabicText.digits', () {
    test('converts western digits to Arabic-Indic', () {
      expect(ArabicText.digits(0), '٠');
      expect(ArabicText.digits(604), '٦٠٤');
    });
  });

  group('ArabicText.normalize', () {
    test('drops tashkeel and unifies alif forms', () {
      expect(ArabicText.normalize('ٱلْحَمْدُ'), 'الحمد');
      expect(ArabicText.normalize('أَعُوذُ'), 'اعوذ');
    });

    test('unifies ta marbuta and alif maqsura', () {
      expect(ArabicText.normalize('رحمة'), ArabicText.normalize('رحمه'));
      expect(ArabicText.normalize('هدى'), 'هدي');
    });
  });
}
