import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../../../core/settings/app_settings_cubit.dart';
import '../../../../core/settings/app_settings_state.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../../translation/domain/translation.dart';
import '../../../translation/view/translation_cubit.dart';
import '../../domain/models/ayah.dart';
import '../../domain/models/ayah_ref.dart';
import '../cubit/reader_cubit.dart';
import '../cubit/reader_state.dart';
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
    _loadTranslation();
  }

  void _loadTranslation() {
    final surah = context.read<ReaderCubit>().state.surah;
    if (surah == null) return;
    context.read<TranslationCubit>().load(context.read<AppSettingsCubit>().state.translation, surah.number);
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
    final language = context.select((AppSettingsCubit c) => c.state.translation);
    final surah = state.surah!;
    final focus = state.focus;
    final anchor = state.anchor;
    final start = anchor != null && anchor.surah == surah.number ? anchor.ayah : 0;
    // What is loaded may still belong to the language or surah before.
    final loaded = context.watch<TranslationCubit>().state;
    final translation =
        loaded.translation == language && loaded.surah == surah.number ? loaded : const TranslationState();
    final list = ScrollablePositionedList.builder(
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SurahHeader(surah: surah, basmala: state.basmala, fontSize: fontSize),
                if (language != null) _TranslationStatus(language: language, state: translation),
              ],
            ),
          );
        }
        final ayah = state.ayahs[i - 1];
        final translated = translation.ayahs[ayah.number];
        return AyahTile(
          ayah: ayah,
          fontSize: fontSize,
          bookmarked: state.bookmarks.contains(ayah.ref),
          highlighted: focus == ayah.ref,
          playing: widget.playing == ayah.ref,
          onTap: () => widget.onAyahTap(ayah),
          translation: translated == null
              ? null
              : Text(
                  translated.text,
                  textDirection: language!.direction,
                  style: TextStyle(fontSize: 15, height: 1.6, color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
        );
      },
    );
    return MultiBlocListener(
      listeners: [
        BlocListener<AppSettingsCubit, AppSettingsState>(
          listenWhen: (old, now) => old.translation != now.translation,
          listener: (_, _) => _loadTranslation(),
        ),
        BlocListener<ReaderCubit, ReaderState>(
          listenWhen: (old, now) => old.surah != now.surah,
          listener: (_, _) => _loadTranslation(),
        ),
      ],
      child: list,
    );
  }
}

/// Under the surah title: the source, and how the download is going.
class _TranslationStatus extends StatelessWidget {
  const _TranslationStatus({required this.language, required this.state});

  final Translation language;
  final TranslationState state;

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Column(
        children: [
          Text(language.credit, textAlign: TextAlign.center, textDirection: TextDirection.ltr, style: muted),
          if (state.loading)
            const Padding(
              padding: EdgeInsets.only(top: AppSpacing.sm),
              child: LinearProgressIndicator(minHeight: 2, semanticsLabel: 'جارٍ تحميل الترجمة'),
            ),
          if (state.failed)
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              children: [
                Text('تعذّر تحميل الترجمة', style: muted.copyWith(fontSize: 13)),
                TextButton(onPressed: context.read<TranslationCubit>().retry, child: const Text('حاول مرة أخرى')),
              ],
            ),
        ],
      ),
    );
  }
}
