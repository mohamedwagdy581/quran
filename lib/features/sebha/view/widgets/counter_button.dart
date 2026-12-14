import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_text.dart';
import '../../../../core/utils/arabic_text.dart';

/// The big round tasbeeh button with a progress ring for the target.
class CounterButton extends StatelessWidget {
  const CounterButton({
    super.key,
    required this.count,
    required this.phrase,
    required this.goalLabel,
    required this.progress,
    required this.onTap,
  });

  static const size = 214.0;
  static const ringWidth = 12.0;

  final int count;
  final String phrase;
  final String goalLabel;

  /// 0..1 of the current round.
  final double progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      label: 'سبّح',
      button: true,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _RingPainter(
            progress: progress,
            color: cs.primary,
            track: cs.secondaryContainer,
          ),
          child: Padding(
            padding: const EdgeInsets.all(ringWidth),
            child: Material(
              color: cs.primary,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 4,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          ArabicText.digits(count),
                          style: TextStyle(
                            fontSize: 58,
                            fontWeight: FontWeight.w700,
                            height: 1,
                            color: cs.onPrimary,
                          ),
                        ),
                      ),
                      Text(
                        phrase,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppText.uthmaniFont,
                          fontSize: phrase.length > 14 ? 17 : 20,
                          height: 1.4,
                          color: cs.onPrimary,
                        ),
                      ),
                      Text(
                        goalLabel,
                        style: TextStyle(
                          fontSize: 13,
                          color: cs.onPrimary.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.color, required this.track});

  final double progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const w = CounterButton.ringWidth;
    final rect = (Offset.zero & size).deflate(w / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w;
    canvas.drawArc(rect, 0, 2 * math.pi, false, paint..color = track);
    final p = progress.clamp(0.0, 1.0);
    if (p > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * p,
        false,
        paint
          ..color = color
          ..strokeCap = p < 1 ? StrokeCap.round : StrokeCap.butt,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color || old.track != track;
}
