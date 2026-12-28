import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../../../core/ui/app_text.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../domain/models/ayah.dart';
import '../../domain/models/mushaf_line.dart';
import '../../domain/models/surah.dart';
import 'mushaf_frame_painter.dart';

/// Sizes that show a page of 15 lines in [space].
class MushafFit {
  const MushafFit._(this.fontSize, this.lineHeight, this.width);

  /// [widest] is the natural width of the page's widest line, in ems.
  factory MushafFit(Size space, double widest) {
    // The print stretches and squeezes its letters to fill every line. Sizing
    // for the widest line would make the whole page small, so the widest ones
    // are squeezed a little instead.
    final ems = (widest * .88).clamp(15.5, 18.0);
    final byWidth = space.width / ems;
    final byHeight = space.height / lines / _minLine;
    // Too short a screen (a phone on its side): keep it readable and scroll.
    final size = byHeight >= minFontSize ? math.min(byWidth, byHeight) : math.min(byWidth, 24.0);
    return MushafFit._(size, (space.height / lines).clamp(size * _minLine, size * _maxLine), size * ems);
  }

  static const lines = 15;
  static const minFontSize = 17.0;
  static const _minLine = 1.7, _maxLine = 2.5;

  final double fontSize, lineHeight;

  /// Width that every full line fills.
  final double width;
}

/// One page, line for line like the printed Madinah mushaf. With [zoom] above 1
/// the text is larger, runs on freely and scrolls.
class MushafPage extends StatelessWidget {
  const MushafPage({
    super.key,
    required this.page,
    required this.lines,
    required this.ayahs,
    required this.surahs,
    required this.basmala,
    required this.span,
    required this.framed,
    required this.style,
    this.zoom = 1,
    this.legend,
  });

  final int page;
  final List<MushafLine> lines;
  final List<Ayah> ayahs;
  final List<Surah> surahs;
  final String basmala;

  /// Text of some words of an ayah, with their tap and highlight.
  final InlineSpan Function(AyahPart part) span;

  /// Inside the ornamented frame.
  final bool framed;

  /// Colour and weight of the text; the page sets its size and font.
  final TextStyle style;
  final double zoom;

  /// Shown between the page and its number.
  final Widget? legend;

  // Not merged with the theme's text style, so what is measured is what shows.
  TextStyle _font(double size, {double? height, double? wordSpacing}) => style.copyWith(
        inherit: false,
        fontFamily: AppText.quranFont,
        fontSize: size,
        height: height,
        wordSpacing: wordSpacing,
      );

  static const _space = TextSpan(text: ' ');

  List<InlineSpan> _spans(MushafLine line) => switch (line) {
        MushafTitle() => const [],
        MushafBasmala() => [TextSpan(text: basmala)],
        MushafText(:final parts) => [
            for (final (i, p) in parts.indexed) ...[if (i > 0) _space, span(p)],
          ],
      };

  /// Natural width of a line, in ems.
  double _ems(List<InlineSpan> spans) {
    const size = 100.0;
    final painter = TextPainter(
      text: TextSpan(children: spans, style: _font(size)),
      textDirection: TextDirection.rtl,
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width / size;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 12);
    final first = ayahs.first;
    final spans = [for (final l in lines) _spans(l)];
    final ems = [for (final s in spans) s.isEmpty ? 0.0 : _ems(s)];

    final content = LayoutBuilder(builder: (context, box) {
      final fit = MushafFit(box.biggest, ems.reduce(math.max));
      return SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: zoom > 1
                ? _flow(fit.fontSize * zoom)
                : [for (final (i, l) in lines.indexed) _line(l, spans[i], ems[i], i, fit)],
          ),
        ),
      );
    });

    return MediaQuery.withNoTextScaling(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xs, AppSpacing.sm, AppSpacing.xs, AppSpacing.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xs,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('سورة ${surahs[first.surahNumber - 1].nameAr}', style: muted),
                  Text('الجزء ${ArabicText.digits(first.juz)}', style: muted),
                ],
              ),
            ),
            Expanded(
              child: framed
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        RepaintBoundary(
                          child: ExcludeSemantics(
                            child: CustomPaint(painter: MushafFramePainter.of(theme.brightness)),
                          ),
                        ),
                        Padding(padding: const EdgeInsets.symmetric(horizontal: 23, vertical: 20), child: content),
                      ],
                    )
                  : Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm), child: content),
            ),
            ?legend,
            Center(child: Text(ArabicText.digits(page), style: muted.copyWith(fontSize: 14))),
          ],
        ),
      ),
    );
  }

  Widget _line(MushafLine line, List<InlineSpan> spans, double ems, int index, MushafFit fit) {
    if (line is MushafTitle) {
      return _SurahTitle(surah: surahs[line.surahNumber - 1], height: fit.lineHeight, width: fit.width);
    }
    final natural = ems * fit.fontSize;
    final last = index == lines.length - 1 || lines[index + 1] is! MushafText;
    // Al-Fatiha, the first page of Al-Baqarah and the short lines that end a
    // surah are centred in the print; every other line is full.
    final centred =
        line is! MushafText || page <= 2 || natural < fit.width * (last ? .8 : .6);
    final gaps = line is MushafText ? line.words - 1 : 0;
    final squeezed = natural > fit.width;
    final text = RichText(
      text: TextSpan(
        children: spans,
        style: _font(
          fit.fontSize,
          height: fit.lineHeight / fit.fontSize,
          wordSpacing: centred || squeezed || gaps == 0 ? null : (fit.width - natural) / gaps,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.rtl,
    );
    // Laid out with room to spare: at its exact width, rounding could push the
    // last word onto another line.
    final room = math.max(natural, fit.width) + fit.fontSize;
    return SizedBox(
      width: fit.width,
      height: fit.lineHeight,
      child: OverflowBox(
        minWidth: room,
        maxWidth: room,
        child: squeezed ? Transform.scale(scaleX: fit.width / natural, child: text) : text,
      ),
    );
  }

  /// The page as running text, with a title wherever a surah starts.
  List<Widget> _flow(double size) {
    final blocks = <Widget>[];
    var run = <InlineSpan>[];
    Widget text(List<InlineSpan> children, TextAlign align) => SizedBox(
          width: double.infinity,
          child: RichText(
            text: TextSpan(children: children, style: _font(size, height: 1.9)),
            textAlign: align,
            textDirection: TextDirection.rtl,
          ),
        );
    void flush() {
      if (run.isNotEmpty) blocks.add(text(run, TextAlign.justify));
      run = [];
    }

    for (final a in ayahs) {
      if (a.number == 1) {
        flush();
        final surah = surahs[a.surahNumber - 1];
        blocks.add(_SurahTitle(surah: surah, height: 48));
        if (surah.showsBasmala) blocks.add(text([TextSpan(text: basmala)], TextAlign.center));
      }
      run
        ..add(span((ayah: a, start: 0, end: a.text.length)))
        ..add(_space);
    }
    flush();
    return blocks;
  }
}

/// One-line surah title, no taller than a line of text.
class _SurahTitle extends StatelessWidget {
  const _SurahTitle({required this.surah, required this.height, this.width});

  final Surah surah;
  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: height - 6,
      width: width,
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: scheme.tertiary, width: 1.2),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text('سورة ${surah.nameAr}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ),
    );
  }
}
