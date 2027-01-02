import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/qibla_math.dart';

/// Compass dial (rotates by -heading) with a needle + Kaaba marker pointing
/// at the qibla. Rotations take the shortest way so 359° -> 1° doesn't spin.
class QiblaCompass extends StatefulWidget {
  const QiblaCompass({super.key, required this.heading, required this.qibla, required this.aligned, this.size = 270});

  final double heading;
  final double qibla;
  final bool aligned;
  final double size;

  @override
  State<QiblaCompass> createState() => _QiblaCompassState();
}

class _QiblaCompassState extends State<QiblaCompass> {
  static const _duration = Duration(milliseconds: 250);

  // Unwrapped (continuous) angles in degrees.
  late double _dial = -widget.heading;
  late double _needle = QiblaMath.relative(widget.qibla, widget.heading);

  @override
  void didUpdateWidget(QiblaCompass old) {
    super.didUpdateWidget(old);
    _dial = QiblaMath.unwrap(_dial, -widget.heading);
    _needle = QiblaMath.unwrap(_needle, QiblaMath.relative(widget.qibla, widget.heading));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final size = widget.size;
    return Semantics(
      label: widget.aligned ? 'متوجّه إلى القبلة' : 'بوصلة القبلة',
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedRotation(
              key: const ValueKey('qibla-dial'),
              turns: _dial / 360,
              duration: _duration,
              child: CustomPaint(
                size: Size.square(size),
                painter: _DialPainter(
                  face: scheme.surfaceContainerHigh,
                  ring: widget.aligned ? scheme.primary : scheme.outlineVariant,
                  ticks: scheme.onSurfaceVariant,
                  north: scheme.error,
                  letters: scheme.onSurface,
                  textDirection: Directionality.of(context),
                ),
              ),
            ),
            AnimatedRotation(
              key: const ValueKey('qibla-needle'),
              turns: _needle / 360,
              duration: _duration,
              child: CustomPaint(
                size: Size.square(size),
                painter: _NeedlePainter(
                  needle: widget.aligned ? scheme.primary : scheme.onSurface,
                  kaaba: scheme.tertiary,
                  kaabaBorder: scheme.onTertiary,
                ),
              ),
            ),
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.aligned ? scheme.primary : scheme.onSurface,
                border: Border.all(color: scheme.surface, width: 3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.face,
    required this.ring,
    required this.ticks,
    required this.north,
    required this.letters,
    required this.textDirection,
  });

  final Color face, ring, ticks, north, letters;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    canvas.drawCircle(c, r - 3, Paint()..color = face);
    canvas.drawCircle(
      c,
      r - 3,
      Paint()
        ..color = ring
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );

    final tick = Paint()
      ..color = ticks
      ..strokeCap = StrokeCap.round;
    for (var d = 0; d < 360; d += 15) {
      final major = d % 90 == 0;
      final a = (d - 90) * math.pi / 180;
      final dir = Offset(math.cos(a), math.sin(a));
      tick.strokeWidth = major ? 3 : 1.5;
      canvas.drawLine(c + dir * (r - 10), c + dir * (r - (major ? 22 : 16)), tick);
    }

    const labels = ['N', 'E', 'S', 'W'];
    for (var i = 0; i < 4; i++) {
      final a = (i * 90 - 90) * math.pi / 180;
      final p = c + Offset(math.cos(a), math.sin(a)) * (r - 38);
      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(color: i == 0 ? north : letters, fontSize: 18, fontWeight: FontWeight.w800),
        ),
        textDirection: textDirection,
      )..layout();
      tp.paint(canvas, p - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.face != face || old.ring != ring || old.ticks != ticks || old.north != north || old.letters != letters;
}

class _NeedlePainter extends CustomPainter {
  _NeedlePainter({required this.needle, required this.kaaba, required this.kaabaBorder});

  final Color needle, kaaba, kaabaBorder;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    canvas.drawLine(
      c,
      c - Offset(0, r - 56),
      Paint()
        ..color = needle
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    // Kaaba marker: gold block near the rim.
    final rect = Rect.fromCenter(center: c - Offset(0, r - 40), width: 26, height: 26);
    final rr = RRect.fromRectAndRadius(rect, const Radius.circular(4));
    canvas.drawRRect(rr, Paint()..color = kaaba);
    canvas.drawRRect(
      rr,
      Paint()
        ..color = kaabaBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawLine(
      rect.centerLeft + const Offset(0, -5),
      rect.centerRight + const Offset(0, -5),
      Paint()
        ..color = kaabaBorder
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_NeedlePainter old) =>
      old.needle != needle || old.kaaba != kaaba || old.kaabaBorder != kaabaBorder;
}
