import 'package:flutter_compass/flutter_compass.dart';

import '../domain/heading_source.dart';

/// [HeadingSource] backed by the flutter_compass plugin.
class FlutterCompassHeadingSource implements HeadingSource {
  const FlutterCompassHeadingSource();

  @override
  Stream<HeadingReading>? get readings {
    final events = FlutterCompass.events;
    if (events == null) return null;
    return events.where((e) => e.heading != null).map((e) {
      final acc = e.accuracy;
      // iOS reports a negative accuracy when the heading is invalid.
      return HeadingReading(heading: e.heading!, accuracy: acc == null || acc < 0 ? null : acc);
    });
  }
}
