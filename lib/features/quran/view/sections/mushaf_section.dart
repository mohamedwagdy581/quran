import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/settings/app_settings_cubit.dart';
import '../../../../core/settings/app_settings_state.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../../../core/ui/app_text.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../domain/models/ayah.dart';
import '../../domain/models/ayah_ref.dart';
import '../../domain/models/tajweed.dart';
import '../../domain/repos/quran_repo.dart';
import '../cubit/reader_cubit.dart';
import '../cubit/reader_state.dart';
import '../widgets/ornamented_page.dart';
import '../widgets/surah_header.dart';
import '../widgets/tajweed_colors.dart';
import '../widgets/tajweed_legend.dart';

/// Page-by-page reading, like the printed Madinah Mushaf (604 pages).
class MushafSection extends StatefulWidget {
  const MushafSection({super.key, required this.onAyahTap, this.playing});

  final void Function(Ayah ayah) onAyahTap;
  final AyahRef? playing;

  @override
  State<MushafSection> createState() => _MushafSectionState();
}

class _MushafSectionState extends State<MushafSection> {
  late final PageController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: context.read<ReaderCubit>().state.page - 1);
  }

  @override
  void didUpdateWidget(MushafSection old) {
    super.didUpdateWidget(old);
    // Follow the recitation onto the next page.
    final p = widget.playing;
    if (p == null || p == old.playing) return;
    context.read<ReaderCubit>().pageOf(p).then((page) {
      if (page != null && mounted && _controller.hasClients && _controller.page?.round() != page - 1) {
        _controller.animateToPage(page - 1, duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ReaderCubit>();
    return PageView.builder(
      controller: _controller,
      itemCount: QuranRepo.pageCount,
      onPageChanged: (i) => cubit.onPageChanged(i + 1),
      itemBuilder: (_, i) => _MushafPage(page: i + 1, onAyahTap: widget.onAyahTap, playing: widget.playing),
    );
  }
}

class _MushafPage extends StatefulWidget {
  const _MushafPage({required this.page, required this.onAyahTap, this.playing});

  final int page;
  final void Function(Ayah ayah) onAyahTap;
  final AyahRef? playing;

  @override
  State<_MushafPage> createState() => _MushafPageState();
}

class _MushafPageState extends State<_MushafPage> {
  late final Future<List<Ayah>> _ayahs = context.read<ReaderCubit>().pageAyahs(widget.page);
  late final _tajweed = context.read<ReaderCubit>().pageTajweed(widget.page);
  final _recognizers = <TapGestureRecognizer>[];

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  TapGestureRecognizer _tap(Ayah a) {
    final r = TapGestureRecognizer()..onTap = () => widget.onAyahTap(a);
    _recognizers.add(r);
    return r;
  }

  /// Text of one ayah in a page: tappable, and highlighted while it is recited
  /// or when the reader was opened on it.
  /// With [tajweed], its letters are coloured by rule; the text stays the same.
  TextSpan _span(Ayah a, ReaderState state, ColorScheme scheme, [List<TajweedRun>? tajweed]) {
    final tap = _tap(a);
    final style = widget.playing == a.ref
        ? TextStyle(backgroundColor: scheme.tertiaryContainer)
        : state.focus == a.ref
            ? TextStyle(backgroundColor: scheme.primaryContainer.withValues(alpha: .6))
            : null;
    final text = '${a.text} ';
    if (tajweed == null || tajweed.isEmpty) return TextSpan(text: text, recognizer: tap, style: style);

    final colors = TajweedColors.forBrightness(scheme.brightness);
    var at = 0;
    final parts = <TextSpan>[];
    for (final r in tajweed) {
      if (r.start > at) parts.add(TextSpan(text: text.substring(at, r.start), recognizer: tap));
      parts.add(TextSpan(
        text: text.substring(r.start, r.end),
        recognizer: tap,
        style: TextStyle(color: colors.of(r.rule)),
      ));
      at = r.end;
    }
    parts.add(TextSpan(text: text.substring(at), recognizer: tap));
    return TextSpan(style: style, children: parts);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ReaderCubit>().state;
    final style = context.select((AppSettingsCubit c) => c.state.mushafStyle);
    final fontSize = context.select((AppSettingsCubit c) => c.state.quranFontSize);
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant, fontSize: 12);

    return FutureBuilder<List<Ayah>>(
      future: _ayahs,
      builder: (context, snap) {
        final ayahs = snap.data;
        if (ayahs == null || ayahs.isEmpty) return const Center(child: CircularProgressIndicator());
        for (final r in _recognizers) {
          r.dispose();
        }
        _recognizers.clear();

        if (style.framed) {
          Widget framed([Map<int, List<TajweedRun>>? tajweed]) => OrnamentedPage(
                page: widget.page,
                ayahs: ayahs,
                surahs: state.surahs,
                basmala: state.basmala,
                span: (a) => _span(a, state, scheme, tajweed?[a.id]),
                legend: style == MushafStyle.tajweed ? const TajweedLegend() : null,
              );
          if (style != MushafStyle.tajweed) return framed();
          return FutureBuilder(future: _tajweed, builder: (_, snap) => framed(snap.data));
        }

        // Split the page into blocks: a surah header wherever a surah starts,
        // and runs of continuous text between them.
        final blocks = <Widget>[];
        var run = <InlineSpan>[];
        void flush() {
          if (run.isEmpty) return;
          blocks.add(Text.rich(
            TextSpan(children: run),
            textAlign: TextAlign.justify,
            style: TextStyle(fontFamily: AppText.quranFont, fontSize: fontSize, height: 2.0, color: scheme.onSurface),
          ));
          run = [];
        }

        for (final a in ayahs) {
          if (a.number == 1) {
            flush();
            blocks.add(Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: SurahHeader(surah: state.surahs[a.surahNumber - 1], basmala: state.basmala, fontSize: fontSize),
            ));
          }
          run.add(_span(a, state, scheme));
        }
        flush();

        final first = ayahs.first;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('سورة ${state.surahs[first.surahNumber - 1].nameAr}', style: muted),
                  Text('الجزء ${ArabicText.digits(first.juz)}', style: muted),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              ...blocks,
              const SizedBox(height: AppSpacing.md),
              Center(child: Text(ArabicText.digits(widget.page), style: muted.copyWith(fontSize: 14))),
            ],
          ),
        );
      },
    );
  }
}
