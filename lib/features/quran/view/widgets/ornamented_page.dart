import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../../../core/ui/app_text.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../domain/models/ayah.dart';
import '../../domain/models/surah.dart';
import 'fit_font_size.dart';
import 'mushaf_frame_painter.dart';

/// A whole mushaf page inside an ornamented frame. The text takes the largest
/// size that shows the full page; when even the smallest readable size is too
/// tall, the text scrolls inside the frame.
class OrnamentedPage extends StatefulWidget {
  const OrnamentedPage({
    super.key,
    required this.page,
    required this.ayahs,
    required this.surahs,
    required this.basmala,
    required this.span,
    this.legend,
  });

  final int page;
  final List<Ayah> ayahs;
  final List<Surah> surahs;
  final String basmala;

  /// Text of one ayah, with its tap and highlight.
  final InlineSpan Function(Ayah ayah) span;

  /// Shown between the frame and the page number.
  final Widget? legend;

  static const minFontSize = 17.0;
  static const maxFontSize = 30.0;

  @override
  State<OrnamentedPage> createState() => _OrnamentedPageState();
}

class _OrnamentedPageState extends State<OrnamentedPage> {
  static const _inset = EdgeInsets.symmetric(horizontal: 25, vertical: 20);
  static const _titleHeight = 40.0;

  Size? _fittedFor;
  double _fontSize = OrnamentedPage.minFontSize;

  @override
  void didUpdateWidget(OrnamentedPage old) {
    super.didUpdateWidget(old);
    if (old.page != widget.page) _fittedFor = null;
  }

  /// The page from top to bottom: a [Surah] where one starts, and the
  /// continuous text between them.
  List<Object> _blocks() {
    final blocks = <Object>[];
    for (final a in widget.ayahs) {
      if (a.number == 1) blocks.add(widget.surahs[a.surahNumber - 1]);
      if (blocks.isEmpty || blocks.last is Surah) blocks.add(<InlineSpan>[]);
      (blocks.last as List<InlineSpan>).add(widget.span(a));
    }
    return blocks;
  }

  // Not merged with the theme's text style, so what is measured is what shows.
  static TextStyle _style(double size, Color color) =>
      TextStyle(inherit: false, fontFamily: AppText.quranFont, fontSize: size, height: 1.78, color: color);

  static double _textHeight(InlineSpan text, TextAlign align, double width) {
    final painter = TextPainter(text: text, textAlign: align, textDirection: TextDirection.rtl)
      ..layout(minWidth: width, maxWidth: width);
    final height = painter.height;
    painter.dispose();
    return height;
  }

  TextSpan _basmala(double size, Color color) => TextSpan(text: widget.basmala, style: _style(size, color));

  double _heightAt(List<Object> blocks, double size, double width, Color color) {
    var height = 0.0;
    for (final b in blocks) {
      if (b is Surah) {
        height += _titleHeight;
        if (b.showsBasmala) height += _textHeight(_basmala(size, color), TextAlign.center, width);
      } else {
        height += _textHeight(
          TextSpan(children: b as List<InlineSpan>, style: _style(size, color)),
          TextAlign.justify,
          width,
        );
      }
    }
    return height;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant, fontSize: 12);
    final first = widget.ayahs.first;
    final blocks = _blocks();

    return MediaQuery.withNoTextScaling(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.sm, AppSpacing.sm, AppSpacing.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xs,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('سورة ${widget.surahs[first.surahNumber - 1].nameAr}', style: muted),
                  Text('الجزء ${ArabicText.digits(first.juz)}', style: muted),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  RepaintBoundary(
                    child: ExcludeSemantics(
                      child: CustomPaint(painter: MushafFramePainter.of(theme.brightness)),
                    ),
                  ),
                  Padding(
                    padding: _inset,
                    child: LayoutBuilder(builder: (context, box) => _content(blocks, box.biggest, scheme)),
                  ),
                ],
              ),
            ),
            ?widget.legend,
            Center(child: Text(ArabicText.digits(widget.page), style: muted.copyWith(fontSize: 14))),
          ],
        ),
      ),
    );
  }

  Widget _content(List<Object> blocks, Size space, ColorScheme scheme) {
    final color = scheme.onSurface;
    if (_fittedFor != space) {
      _fittedFor = space;
      _fontSize = fitFontSize(
        maxHeight: space.height,
        min: OrnamentedPage.minFontSize,
        max: OrnamentedPage.maxFontSize,
        heightAt: (size) => _heightAt(blocks, size, space.width, color),
      );
    }
    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: math.max(0, space.height)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final b in blocks)
              if (b is Surah) ...[
                _SurahTitle(surah: b, height: _titleHeight),
                if (b.showsBasmala)
                  RichText(
                    text: _basmala(_fontSize, color),
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                  ),
              ] else
                RichText(
                  text: TextSpan(children: b as List<InlineSpan>, style: _style(_fontSize, color)),
                  textAlign: TextAlign.justify,
                  textDirection: TextDirection.rtl,
                ),
          ],
        ),
      ),
    );
  }
}

/// One-line surah title, small enough to leave the page to the text.
class _SurahTitle extends StatelessWidget {
  const _SurahTitle({required this.surah, required this.height});

  final Surah surah;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: height - 6,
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
