import 'package:flutter_test/flutter_test.dart';
import 'package:quran/features/qibla/domain/maps_urls.dart';
import 'package:quran/features/qibla/domain/qibla_math.dart';

void main() {
  group('QiblaMath', () {
    test('normalize maps any angle into [0, 360)', () {
      expect(QiblaMath.normalize(0), 0);
      expect(QiblaMath.normalize(360), 0);
      expect(QiblaMath.normalize(-10), 350);
      expect(QiblaMath.normalize(725), 5);
    });

    test('relative angle is signed and in (-180, 180]', () {
      expect(QiblaMath.relative(136, 100), 36);
      expect(QiblaMath.relative(100, 136), -36);
      expect(QiblaMath.relative(2, 358), 4); // wrap-around
      expect(QiblaMath.relative(358, 2), -4);
      expect(QiblaMath.relative(180, 0), 180);
      expect(QiblaMath.relative(0, 180), 180);
    });

    test('aligned within ±5° including wrap-around', () {
      expect(QiblaMath.isAligned(2, 358), isTrue);
      expect(QiblaMath.isAligned(358, 2), isTrue);
      expect(QiblaMath.isAligned(136, 141), isTrue);
      expect(QiblaMath.isAligned(136, 142), isFalse);
      expect(QiblaMath.isAligned(10, 350), isFalse);
    });

    test('unwrap takes the shortest way', () {
      expect(QiblaMath.unwrap(359, 1), 361);
      expect(QiblaMath.unwrap(-359, -1), -361);
      expect(QiblaMath.unwrap(720, 10), 730);
      expect(QiblaMath.unwrap(10, 350), -10);
    });

    test('poor accuracy and cardinal names', () {
      expect(QiblaMath.isPoorAccuracy(null), isFalse);
      expect(QiblaMath.isPoorAccuracy(15), isFalse);
      expect(QiblaMath.isPoorAccuracy(45), isTrue);
      expect(QiblaMath.cardinal(136), 'الجنوب الشرقي');
      expect(QiblaMath.cardinal(359), 'الشمال');
    });
  });

  group('MapsUrls', () {
    test('nearby mosques uses the documented api=1 search form', () {
      final url = MapsUrls.nearbyMosques();
      expect(url, 'https://www.google.com/maps/search/?api=1&query=%D9%85%D8%B3%D8%AC%D8%AF');
      final uri = Uri.parse(url);
      expect(uri.queryParameters, {'api': '1', 'query': 'مسجد'});
    });

    test('directions to al-Masjid al-Haram', () {
      final uri = Uri.parse(MapsUrls.directionsToHaram());
      expect(uri.host, 'www.google.com');
      expect(uri.path, '/maps/dir/');
      expect(uri.queryParameters, {'api': '1', 'destination': '21.4225241,39.8261818'});
    });
  });
}
