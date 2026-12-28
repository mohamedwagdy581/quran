import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/settings/app_settings_cubit.dart';
import '../../../../core/settings/app_settings_state.dart';
import '../../../../core/ui/app_text.dart';
import '../../domain/models/ayah.dart';
import '../../domain/models/ayah_ref.dart';
import '../../domain/models/mushaf_line.dart';
import '../../domain/models/tajweed.dart';
import '../../domain/repos/quran_repo.dart';
import '../cubit/reader_cubit.dart';
import '../cubit/reader_state.dart';
import '../widgets/mushaf_page.dart';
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
  late final _page = _load(context.read<ReaderCubit>());
  late final _tajweed = context.read<ReaderCubit>().pageTajweed(widget.page);
  final _recognizers = <Ayah, TapGestureRecognizer>{};

  Future<(List<Ayah>, List<MushafLine>)> _load(ReaderCubit cubit) async =>
      (await cubit.pageAyahs(widget.page), await cubit.pageLines(widget.page));

  @override
  void dispose() {
    for (final r in _recognizers.values) {
      r.dispose();
    }
    super.dispose();
  }

  /// Some words of an ayah: tappable, and highlighted while it is recited or
  /// when the reader was opened on it.
  /// With [tajweed], its letters are coloured by rule; the text stays the same.
  TextSpan _span(AyahPart part, ReaderState state, ColorScheme scheme, bool bold, [List<TajweedRun>? tajweed]) {
    final (ayah: a, :start, :end) = part;
    final tap = _recognizers[a] ??= TapGestureRecognizer()..onTap = () => widget.onAyahTap(a);
    final style = widget.playing == a.ref
        ? TextStyle(backgroundColor: scheme.tertiaryContainer)
        : state.focus == a.ref
            ? TextStyle(backgroundColor: scheme.primaryContainer.withValues(alpha: .6))
            : null;
    TextSpan plain(int from, int to, [TextStyle? style]) =>
        TextSpan(text: a.text.substring(from, to), recognizer: tap, style: style);

    final runs = [
      for (final r in tajweed ?? const <TajweedRun>[])
        if (r.end > start && r.start < end) r,
    ];
    if (runs.isEmpty) return plain(start, end, style);

    final colors = TajweedColors.forBrightness(scheme.brightness);
    var at = start;
    final parts = <TextSpan>[];
    for (final r in runs) {
      final (from, to) = (math.max(r.start, start), math.min(r.end, end));
      if (from > at) parts.add(plain(at, from));
      final color = colors.of(r.rule);
      parts.add(plain(from, to, TextStyle(color: color, shadows: bold ? AppText.heavier(color) : null)));
      at = to;
    }
    if (at < end) parts.add(plain(at, end));
    return TextSpan(style: style, children: parts);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ReaderCubit>().state;
    final settings = context.watch<AppSettingsCubit>().state;
    final style = settings.mushafStyle;
    final scheme = Theme.of(context).colorScheme;

    return FutureBuilder(
      future: _page,
      builder: (context, snap) {
        final (ayahs, lines) = snap.data ?? (const <Ayah>[], const <MushafLine>[]);
        if (ayahs.isEmpty) return const Center(child: CircularProgressIndicator());

        Widget view([Map<int, List<TajweedRun>>? tajweed]) {
          for (final r in _recognizers.values) {
            r.dispose();
          }
          _recognizers.clear();
          return MushafPage(
            page: widget.page,
            lines: lines,
            ayahs: ayahs,
            surahs: state.surahs,
            basmala: state.basmala,
            span: (part) => _span(part, state, scheme, settings.boldMushaf, tajweed?[part.ayah.id]),
            framed: style.framed,
            style: TextStyle(
              color: scheme.onSurface,
              shadows: settings.boldMushaf ? AppText.heavier(scheme.onSurface) : null,
            ),
            zoom: settings.mushafZoom,
            legend: style == MushafStyle.tajweed ? const TajweedLegend() : null,
          );
        }

        if (style != MushafStyle.tajweed) return view();
        return FutureBuilder(future: _tajweed, builder: (_, snap) => view(snap.data));
      },
    );
  }
}
