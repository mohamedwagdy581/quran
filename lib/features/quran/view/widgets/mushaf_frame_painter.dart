import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Ornamented page border: a band of eight-pointed stars and small leaves.
/// Our own drawing, not copied from any printed mushaf.
class MushafFramePainter extends CustomPainter {
  const MushafFramePainter({required this.band, required this.gold, required this.light});

  MushafFramePainter.of(Brightness brightness)
      : this(
          band: brightness == Brightness.dark ? const Color(0xFF1D3F2A) : const Color(0xFF24593A),
          gold: brightness == Brightness.dark ? const Color(0xFFA98645) : const Color(0xFFB98A35),
          light: brightness == Brightness.dark ? const Color(0xFFE5CD92) : const Color(0xFFF6E7C4),
        );

  /// Width of the coloured band.
  static const bandWidth = 15.0;
  static const _starGap = 22.0;

  final Color band, gold, light;

  @override
  void paint(Canvas canvas, Size size) {
    const b = bandWidth;
    final page = Offset.zero & size;
    if (size.width < b * 3 || size.height < b * 3) return;
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(page)
        ..addRect(page.deflate(b)),
      Paint()..color = band,
    );

    _side(size.width - 2 * b, (at, isStar) {
      for (final y in [b / 2, size.height - b / 2]) {
        isStar ? _star(canvas, Offset(at, y), 4.6) : _leaf(canvas, Offset(at, y), vertical: false);
      }
    });
    _side(size.height - 2 * b, (at, isStar) {
      for (final x in [b / 2, size.width - b / 2]) {
        isStar ? _star(canvas, Offset(x, at), 4.6) : _leaf(canvas, Offset(x, at), vertical: true);
      }
    });

    for (final x in [0.0, size.width - b]) {
      for (final y in [0.0, size.height - b]) {
        final corner = Rect.fromLTWH(x, y, b, b);
        canvas
          ..drawRect(corner, Paint()..color = gold)
          ..drawRect(corner.deflate(1.5), Paint()..color = band);
        _star(canvas, corner.center, 6);
      }
    }

    void line(double inset, double width) => canvas.drawRect(page.deflate(inset), _stroke(gold, width));
    line(.75, 1.5);
    line(b, 1.5);
    line(b + 4, .7);
  }

  /// Spreads stars evenly along one side, with a leaf between each two.
  void _side(double length, void Function(double at, bool isStar) draw) {
    final count = math.max(1, (length / _starGap).round());
    final gap = length / count;
    for (var i = 0; i < count; i++) {
      draw(bandWidth + gap * (i + .5), true);
      if (i < count - 1) draw(bandWidth + gap * (i + 1), false);
    }
  }

  void _star(Canvas canvas, Offset center, double r) {
    final square = Rect.fromCircle(center: Offset.zero, radius: r * .72);
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..drawRect(square, Paint()..color = gold)
      ..rotate(math.pi / 4)
      ..drawRect(square, Paint()..color = gold)
      ..drawCircle(Offset.zero, r * .5, Paint()..color = band)
      ..drawCircle(Offset.zero, r * .24, Paint()..color = light)
      ..restore();
  }

  void _leaf(Canvas canvas, Offset center, {required bool vertical}) {
    canvas
      ..save()
      ..translate(center.dx, center.dy);
    if (vertical) canvas.rotate(math.pi / 2);
    canvas
      ..drawPath(
        Path()
          ..moveTo(-4.6, 0)
          ..quadraticBezierTo(0, -5, 4.6, 0)
          ..quadraticBezierTo(0, 5, -4.6, 0)
          ..close(),
        _stroke(light, 1),
      )
      ..drawCircle(Offset.zero, 1.3, Paint()..color = light)
      ..restore();
  }

  static Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width;

  @override
  bool shouldRepaint(MushafFramePainter old) => old.band != band || old.gold != gold || old.light != light;
}
