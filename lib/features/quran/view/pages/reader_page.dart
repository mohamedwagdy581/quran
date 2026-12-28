import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/app_di.dart';
import '../../../../core/settings/app_settings_cubit.dart';
import '../../../../core/settings/app_settings_state.dart';
import '../../../../core/ui/app_data_state.dart';
import '../../../../core/ui/feedback/app_snackbar.dart';
import '../../../../core/utils/app_links.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/widgets/keep_awake.dart';
import '../../domain/models/ayah.dart';
import '../../../recitation/view/cubit/recitation_cubit.dart';
import '../../../recitation/view/cubit/recitation_state.dart';
import '../../../share_image/ayah_image_sheet.dart';
import '../../../tafsir/view/tafsir_sheet.dart';
import '../../../translation/view/translation_cubit.dart';
import '../../../translation/view/translation_sheet.dart';
import '../../../recitation/view/widgets/player_bar.dart';
import '../cubit/reader_cubit.dart';
import '../sections/mushaf_section.dart';
import '../sections/reader_app_bar.dart';
import '../sections/verses_section.dart';
import '../widgets/ayah_actions_sheet.dart';

class ReaderPage extends StatelessWidget {
  const ReaderPage({super.key, required this.surah, this.ayah}) : page = null;

  /// Opens at the top of a Mushaf page (khatma wird) without highlighting.
  const ReaderPage.atPage(int this.page, {super.key}) : surah = 1, ayah = null;

  final int surah;
  final int? ayah;
  final int? page;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) {
            final cubit = ReaderCubit(AppDI.quranRepo, AppDI.readingRepo);
            final p = page;
            p == null ? cubit.load(surah, ayah: ayah) : cubit.loadPage(p);
            return cubit;
          },
        ),
        BlocProvider(create: (_) => TranslationCubit(AppDI.translationRepo)),
      ],
      child: const _ReaderView(),
    );
  }
}

class _ReaderView extends StatelessWidget {
  const _ReaderView();

  /// Text used for copy and share: the ayah plus its reference.
  static String shareText(Ayah a, String surahName) =>
      '﴿${a.plainText}﴾\n[سورة $surahName: ${ArabicText.digits(a.number)}]';

  void _showActions(BuildContext context, Ayah ayah) {
    final cubit = context.read<ReaderCubit>()..select(ayah);
    final surahName = cubit.state.surahs[ayah.surahNumber - 1].nameAr;
    final translation = context.read<AppSettingsCubit>().state.translation;
    final marked = cubit.state.bookmarks.contains(ayah.ref);

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => AyahActionsSheet(
        ayah: ayah,
        surahName: surahName,
        actions: [
          AyahAction(
            icon: Icons.play_circle_outline,
            label: 'استمع من هنا',
            onTap: () => context.read<RecitationCubit>().playSurah(ayah.surahNumber, fromAyah: ayah.number),
          ),
          AyahAction(
            icon: Icons.repeat_one,
            label: 'الآية دي بس',
            onTap: () => context.read<RecitationCubit>().playAyah(ayah.ref),
          ),
          AyahAction(
            icon: Icons.menu_book_outlined,
            label: 'تفسير',
            onTap: () => TafsirSheet.show(context, ayah, surahName),
          ),
          if (translation != null)
            AyahAction(
              icon: Icons.translate,
              label: 'ترجمة',
              onTap: () => TranslationSheet.show(context, ayah, surahName, translation),
            ),
          AyahAction(
            icon: Icons.image_outlined,
            label: 'صورة',
            onTap: () => AyahImageSheet.show(context, ayah, surahName),
          ),
          AyahAction(
            icon: marked ? Icons.bookmark_remove : Icons.bookmark_add_outlined,
            label: marked ? 'شيل العلامة' : 'علامة',
            onTap: () async {
              final added = await cubit.toggleBookmark(ayah.ref);
              if (context.mounted) AppSnackbar.show(context, added ? 'اتحفظت العلامة' : 'اتشالت العلامة');
            },
          ),
          AyahAction(
            icon: Icons.copy,
            label: 'نسخ',
            onTap: () async {
              await Clipboard.setData(ClipboardData(text: shareText(ayah, surahName)));
              if (context.mounted) AppSnackbar.show(context, 'اتنسخت الآية');
            },
          ),
          AyahAction(
            icon: Icons.share_outlined,
            label: 'مشاركة',
            onTap: () => AppLinks.shareText(shareText(ayah, surahName)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ReaderCubit>().state;
    final mode = context.select((AppSettingsCubit c) => c.state.readingMode);
    final playing = context.select((RecitationCubit c) => c.state.active ? c.state.current : null);
    // A mushaf page is fixed to the screen, so it must end above the
    // system bar. The player covers that space itself while it shows.
    final playerShown = context.select((RecitationCubit c) => c.state.active);
    final bottomInset = !playerShown ? MediaQuery.paddingOf(context).bottom : 0.0;
    final keepAwake = context.select((AppSettingsCubit c) => c.state.keepAwake);
    return KeepAwake(
      enabled: keepAwake,
      child: BlocListener<RecitationCubit, RecitationState>(
        // Verses mode shows one surah: open the next one when auto-next moves on.
        // (Mushaf mode follows page by page on its own.)
        listenWhen: (old, now) =>
            mode == ReadingMode.verses &&
            now.surah != null &&
            old.surah != now.surah &&
            old.surah == context.read<ReaderCubit>().state.surah?.number,
        listener: (context, s) => context.read<ReaderCubit>().load(s.surah!),
        child: Scaffold(
          appBar: const ReaderAppBar(),
          bottomNavigationBar: const PlayerBar(),
          body: AppDataRegion(
            loading: state.status == LoadStatus.loading || state.status == LoadStatus.initial,
            error: state.status == LoadStatus.failure ? 'حصلت مشكلة في فتح السورة' : null,
            child: mode == ReadingMode.verses
                ? VersesSection(
                    key: ValueKey(state.jumps),
                    onAyahTap: (a) => _showActions(context, a),
                    playing: playing,
                  )
                : Padding(
                    padding: EdgeInsets.only(bottom: bottomInset),
                    child: MushafSection(
                      key: ValueKey(state.jumps),
                      onAyahTap: (a) => _showActions(context, a),
                      playing: playing,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
