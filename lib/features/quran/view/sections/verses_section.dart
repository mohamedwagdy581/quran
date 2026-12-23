import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../../../core/settings/app_settings_cubit.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../domain/models/ayah.dart';
import '../../domain/models/ayah_ref.dart';
import '../cubit/reader_cubit.dart';
import '../widgets/ayah_tile.dart';
import '../widgets/surah_header.dart';

/// Ayah-by-ayah reading of one surah.
class VersesSection extends StatefulWidget {
  const VersesSection({super.key, required this.onAyahTap, this.playing, this.scrollController});

  final void Function(Ayah ayah) onAyahTap;

  /// Ayah being recited, highlighted and kept on screen.
  final AyahRef? playing;

  /// Lets the page scroll to an ayah (e.g. when audio moves on).
  final ItemScrollController? scrollController;

  @override
  State<VersesSection> createState() => _VersesSectionState();
}

class _VersesSectionState extends State<VersesSection> {
  final _positions = ItemPositionsListener.create();
  late final _scroll = widget.scrollController ?? ItemScrollController();

  @override
  void initState() {
    super.initState();
    _positions.itemPositions.addListener(_onScroll);
  }

  @override
  void dispose() {
    _positions.itemPositions.removeListener(_onScroll);
    super.dispose();
  }

  @override
  void didUpdateWidget(VersesSection old) {
    super.didUpdateWidget(old);
    final p = widget.playing;
    final shown = context.read<ReaderCubit>().state.surah?.number;
    if (p != null && p != old.playing && p.surah == shown && _scroll.isAttached) {
      _scroll.scrollTo(index: p.ayah, duration: const Duration(milliseconds: 350), alignment: .25);
    }
  }

  void _onScroll() {
    final visible = _positions.itemPositions.value.where((p) => p.itemTrailingEdge > 0.05);
    if (visible.isEmpty) return;
    final first = visible.reduce((a, b) => a.index < b.index ? a : b).index;
    final ayahs = context.read<ReaderCubit>().state.ayahs;
    if (first >= 1 && first <= ayahs.length) context.read<ReaderCubit>().onVisibleAyah(ayahs[first - 1]);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ReaderCubit>().state;
    final fontSize = context.select((AppSettingsCubit c) => c.state.quranFontSize);
    final surah = state.surah!;
    final focus = state.focus;
    final anchor = state.anchor;
    final start = anchor != null && anchor.surah == surah.number ? anchor.ayah : 0;
    return ScrollablePositionedList.builder(
      key: PageStorageKey('verses-${surah.number}'),
      itemScrollController: _scroll,
      itemPositionsListener: _positions,
      initialScrollIndex: start <= 1 ? 0 : start,
      initialAlignment: start <= 1 ? 0 : .12,
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xxl),
      itemCount: state.ayahs.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: SurahHeader(surah: surah, basmala: state.basmala, fontSize: fontSize),
          );
        }
        final ayah = state.ayahs[i - 1];
        return AyahTile(
          ayah: ayah,
          fontSize: fontSize,
          bookmarked: state.bookmarks.contains(ayah.ref),
          highlighted: focus == ayah.ref,
          playing: widget.playing == ayah.ref,
          onTap: () => widget.onAyahTap(ayah),
        );
      },
    );
  }
}
