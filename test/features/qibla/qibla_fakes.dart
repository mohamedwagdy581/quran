import 'dart:async';

import 'package:quran/features/prayer/domain/models/prayer_location.dart';
import 'package:quran/features/qibla/domain/heading_source.dart';

const cairo = PrayerLocation(lat: 30.0444, lng: 31.2357, name: 'القاهرة');

/// Heading source driven by the test. [hasSensor] false = no compass.
class FakeHeadingSource implements HeadingSource {
  FakeHeadingSource({this.hasSensor = true});

  final bool hasSensor;
  final controller = StreamController<HeadingReading>.broadcast();

  void emit(double heading, {double? accuracy}) => controller.add(HeadingReading(heading: heading, accuracy: accuracy));

  @override
  Stream<HeadingReading>? get readings => hasSensor ? controller.stream : null;
}
