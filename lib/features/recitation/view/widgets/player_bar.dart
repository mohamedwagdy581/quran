import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/arabic_text.dart';
import '../cubit/recitation_cubit.dart';
import '../cubit/recitation_state.dart';
import 'reciters_sheet.dart';
import 'repeat_sheet.dart';

/// Bottom player shown while a recitation is loaded.
class PlayerBar extends StatelessWidget {
  const PlayerBar({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RecitationCubit>();
    final s = context.watch<RecitationCubit>().state;
    if (!s.active) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant, fontSize: 12);

    return Material(
      color: scheme.surfaceContainerHigh,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
          ),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => RecitersSheet.show(context),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      spacing: AppSpacing.sm,
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: scheme.primaryContainer,
                          child: Icon(
                            Icons.record_voice_over,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                s.reciter.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                _subtitle(s),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: muted,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'التكرار والتشغيل',
                isSelected: s.repeatOne || s.surahRepeat != 1 || s.autoNext,
                selectedIcon: Icon(
                  s.repeatOne
                      ? Icons.repeat_one
                      : s.surahRepeat != 1
                      ? Icons.repeat_on
                      : Icons.playlist_play,
                  color: scheme.primary,
                ),
                icon: const Icon(Icons.repeat),
                onPressed: () => RepeatSheet.show(context),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'السابقة',
                icon: const Icon(Icons.skip_next),
                onPressed: cubit.previous,
              ),
              SizedBox.square(
                dimension: 52,
                child: IconButton.filled(
                  tooltip: s.playing ? 'إيقاف مؤقت' : 'تشغيل',
                  onPressed: cubit.toggle,
                  icon: s.buffering && !s.error
                      ? SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: scheme.onPrimary,
                          ),
                        )
                      : Icon(
                          s.playing ? Icons.pause : Icons.play_arrow,
                          size: 30,
                        ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'التالية',
                icon: const Icon(Icons.skip_previous),
                onPressed: cubit.next,
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'إغلاق',
                icon: const Icon(Icons.close),
                onPressed: cubit.stop,
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _subtitle(RecitationState s) {
    if (s.error) return 'مفيش اتصال — نزّل السورة الأول';
    final a = s.current;
    final at = a == null ? 'البسملة' : 'آية ${ArabicText.digits(a.ayah)}';
    if (s.surahRepeat <= 1) return 'سورة ${s.surahName} · $at';
    // The pass comes first so a long surah name cannot cut it off.
    return '${ArabicText.digits(s.pass)} من ${ArabicText.digits(s.surahRepeat)} · ${s.surahName} · $at';
  }
}
