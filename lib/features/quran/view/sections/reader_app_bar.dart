import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/settings/app_settings_cubit.dart';
import '../../../../core/settings/app_settings_state.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../../recitation/view/cubit/recitation_cubit.dart';
import '../../domain/models/ayah_ref.dart';
import '../cubit/reader_cubit.dart';
import '../widgets/go_to_sheet.dart';
import '../widgets/mushaf_style_picker.dart';

/// Surah title, reading-mode switch and font size buttons.
class ReaderAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ReaderAppBar({super.key, this.onHifz});

  /// Recite from memory; offered in mushaf mode.
  final VoidCallback? onHifz;

  static const _fontStep = 2.0;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ReaderCubit>().state;
    final settings = context.watch<AppSettingsCubit>();
    final mode = settings.state.readingMode;
    final size = settings.state.quranFontSize;
    final surah = state.surah;
    final onBar = Theme.of(context).appBarTheme.foregroundColor ?? Colors.white;
    final inMushaf = mode == ReadingMode.mushaf;
    // One button more in mushaf mode: narrower ones leave room for the title.
    final buttonStyle = inMushaf
        ? IconButton.styleFrom(
            minimumSize: const Size(40, 48),
            padding: EdgeInsets.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          )
        : null;
    // The size buttons are text, which does not take the bar's icon colour.
    final zoom = settings.state.mushafZoom;
    final canShrink = inMushaf ? zoom > 1 : size > AppSettingsState.minFontSize;
    final canGrow = inMushaf ? zoom < AppSettingsState.maxMushafZoom : size < AppSettingsState.maxFontSize;
    Color sizeColor(bool enabled) => enabled ? onBar : onBar.withValues(alpha: .4);

    void step(int by) => inMushaf
        ? settings.setMushafZoom(zoom + by * AppSettingsState.mushafZoomStep)
        : settings.setQuranFontSize(
            (size + by * _fontStep).clamp(AppSettingsState.minFontSize, AppSettingsState.maxFontSize),
          );

    return AppBar(
      toolbarHeight: 64,
      centerTitle: false,
      titleSpacing: 0,
      title: surah == null
          ? null
          : Tooltip(
              message: 'الانتقال إلى صفحة أو جزء',
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => GoToSheet.show(
                  context,
                  onPage: context.read<ReaderCubit>().goToPage,
                  onJuz: (j) => context.read<ReaderCubit>().goToAyah(AyahRef(j.surahNumber, j.ayahNumber)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('سورة ${surah.nameAr}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                    Text(
                      mode == ReadingMode.mushaf
                          ? 'صفحة ${ArabicText.digits(state.page)}'
                          : '${surah.isMeccan ? 'مكية' : 'مدنية'} · ${ArabicText.digits(surah.ayahCount)} آية',
                      style: TextStyle(fontSize: 12, color: onBar.withValues(alpha: .85)),
                    ),
                  ],
                ),
              ),
            ),
      actions: [
        IconButton(
          style: buttonStyle,
          tooltip: 'استمع إلى السورة',
          icon: const Icon(Icons.headphones),
          onPressed: surah == null
              ? null
              : () {
                  final recitation = context.read<RecitationCubit>();
                  final anchor = state.anchor;
                  final from = anchor != null && anchor.surah == surah.number ? anchor.ayah : 1;
                  recitation.playSurah(surah.number, fromAyah: from);
                },
        ),
        if (inMushaf)
          PopupMenuButton<VoidCallback>(
            style: buttonStyle,
            tooltip: 'المزيد',
            icon: const Icon(Icons.more_vert),
            onSelected: (run) => run(),
            itemBuilder: (_) => [
              if (onHifz case final start?)
                PopupMenuItem(
                  value: start,
                  child: const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.visibility_off_outlined),
                    title: Text('اختبر حفظك'),
                  ),
                ),
              PopupMenuItem(
                value: () => MushafStylePicker.showSheet(context),
                child: const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.palette_outlined),
                  title: Text('شكل الصفحة'),
                ),
              ),
            ],
          ),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: onBar,
            side: BorderSide(color: onBar.withValues(alpha: .6)),
            visualDensity: VisualDensity.compact,
          ),
          onPressed: () =>
              settings.setReadingMode(mode == ReadingMode.verses ? ReadingMode.mushaf : ReadingMode.verses),
          child: Text(mode == ReadingMode.verses ? 'مصحف' : 'آيات'),
        ),
        IconButton(
          style: buttonStyle,
          tooltip: 'تصغير الخط',
          onPressed: canShrink ? () => step(-1) : null,
          icon: Text(
            'أ−',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: sizeColor(canShrink)),
          ),
        ),
        IconButton(
          style: buttonStyle,
          tooltip: 'تكبير الخط',
          onPressed: canGrow ? () => step(1) : null,
          icon: Text(
            'أ+',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: sizeColor(canGrow)),
          ),
        ),
      ],
    );
  }
}
