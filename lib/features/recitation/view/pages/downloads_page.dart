import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/app_di.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../../quran/view/widgets/number_badge.dart';
import '../../domain/models/reciter.dart';
import '../cubit/downloads_cubit.dart';

class DownloadsPage extends StatelessWidget {
  const DownloadsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DownloadsCubit(AppDI.recitationRepo, AppDI.quranRepo, AppDI.recitationCubit.state.reciter)..load(),
      child: const _DownloadsView(),
    );
  }
}

class _DownloadsView extends StatelessWidget {
  const _DownloadsView();

  static String size(int bytes) {
    if (bytes == 0) return 'مفيش مساحة مستخدمة';
    return '${ArabicText.digits((bytes / (1024 * 1024)).ceil())} ميجا';
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DownloadsCubit>();
    final s = context.watch<DownloadsCubit>().state;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('التحميلات')),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            sliver: SliverList.list(children: [
              DropdownMenu<Reciter>(
                expandedInsets: EdgeInsets.zero,
                label: const Text('القارئ'),
                initialSelection: s.reciter,
                onSelected: (r) => r == null ? null : cubit.selectReciter(r),
                dropdownMenuEntries: [for (final r in Reciter.all) DropdownMenuEntry(value: r, label: r.name)],
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: .5),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(spacing: AppSpacing.md, children: [
                  Icon(Icons.sd_storage_outlined, color: scheme.primary),
                  Expanded(
                    child: Text(
                      '${ArabicText.digits(s.downloaded.length)} سورة متحملة · ${size(s.bytes)}\n'
                      'السور المتحملة بتشتغل من غير إنترنت.',
                    ),
                  ),
                ]),
              ),
            ]),
          ),
          SliverList.builder(
            itemCount: s.surahs.length,
            itemBuilder: (_, i) {
              final surah = s.surahs[i];
              final n = surah.number;
              final p = s.progress[n];
              final done = s.downloaded.contains(n);
              final Widget trailing;
              if (p != null) {
                trailing = Row(mainAxisSize: MainAxisSize.min, children: [
                  SizedBox.square(dimension: 26, child: CircularProgressIndicator(value: p == 0 ? null : p, strokeWidth: 3)),
                  IconButton(tooltip: 'إلغاء', icon: const Icon(Icons.close), onPressed: () => cubit.cancel(n)),
                ]);
              } else if (done) {
                trailing = IconButton(
                  tooltip: 'حذف',
                  icon: Icon(Icons.delete_outline, color: scheme.error),
                  onPressed: () => cubit.delete(n),
                );
              } else {
                trailing = IconButton(
                  tooltip: 'تحميل',
                  icon: Icon(s.failed.contains(n) ? Icons.refresh : Icons.download_outlined, color: scheme.primary),
                  onPressed: () => cubit.download(surah),
                );
              }
              return ListTile(
                leading: NumberBadge(n),
                title: Text(surah.nameAr, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(
                  done
                      ? 'متحملة ✓'
                      : s.failed.contains(n)
                          ? 'التحميل وقف — جرّب تاني'
                          : '${ArabicText.digits(surah.ayahCount)} آية',
                  style: TextStyle(color: done ? scheme.primary : s.failed.contains(n) ? scheme.error : null),
                ),
                trailing: trailing,
              );
            },
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
        ],
      ),
    );
  }
}
