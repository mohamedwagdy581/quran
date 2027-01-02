import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/app_di.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../domain/models/ayah_match.dart';
import '../../domain/models/surah.dart';
import '../cubit/search_cubit.dart';
import '../widgets/surah_tile.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key, this.cubit});

  /// Only for tests.
  final SearchCubit? cubit;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => cubit ?? SearchCubit(AppDI.quranRepo), child: const _SearchView());
  }
}

class _SearchView extends StatelessWidget {
  const _SearchView();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SearchCubit>();
    final state = context.watch<SearchCubit>().state;
    final muted = TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant);
    final ayahs = state.visible;
    // Surah names belong to the whole Quran, not to one surah or juz.
    final surahs = state.group == null ? state.surahs : const <Surah>[];
    final total = surahs.length + ayahs.length;

    return Scaffold(
      appBar: AppBar(title: const Text('البحث')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: TextField(
              autofocus: true,
              onChanged: cubit.onQuery,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'اسم سورة أو كلمة من آية (دون تشكيل)',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: state.searching
                    ? const Padding(padding: EdgeInsets.all(14), child: SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)))
                    : null,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
          if (!state.tooShort && !state.searching)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(total == 0 ? 'لا توجد نتائج' : ArabicText.count(total, ArabicText.result), style: muted),
              ),
            ),
          if (state.ayahs.length > 1) _Groups(state: state),
          Expanded(
            child: ListView.separated(
              // A new choice starts from its first result.
              key: ValueKey((state.by, state.group)),
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xl),
              itemCount: total,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, i) {
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: i < surahs.length
                      ? SurahTile(surah: surahs[i], onTap: () => context.push(AppRoutes.read(surahs[i].number)))
                      : _AyahResult(ayahs[i - surahs.length]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Narrows the results to one surah or juz, with the matches in each.
class _Groups extends StatelessWidget {
  const _Groups({required this.state});

  final SearchState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SearchCubit>();
    final groups = state.groups;
    return SizedBox(
      height: 56,
      child: ListView.separated(
        key: ValueKey(state.by),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        itemCount: groups.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, i) {
          if (i == 0) {
            final bySurah = state.by == SearchBy.surah;
            return Center(
              child: ActionChip(
                avatar: const Icon(Icons.swap_horiz, size: 18),
                label: Text(bySurah ? 'حسب السورة' : 'حسب الجزء'),
                tooltip: bySurah ? 'تقسيم النتائج حسب الجزء' : 'تقسيم النتائج حسب السورة',
                onPressed: () => cubit.groupBy(bySurah ? SearchBy.juz : SearchBy.surah),
              ),
            );
          }
          final g = groups[i - 1];
          return Center(
            child: FilterChip(
              key: ValueKey('group-${g.number}'),
              label: Text('${g.label} · ${ArabicText.digits(g.count)}'),
              selected: state.group == g.number,
              onSelected: (_) => cubit.choose(g.number),
            ),
          );
        },
      ),
    );
  }
}

class _AyahResult extends StatelessWidget {
  const _AyahResult(this.match);

  final AyahMatch match;

  @override
  Widget build(BuildContext context) {
    final ayah = match.ayah;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
      onTap: () => context.push(AppRoutes.read(ayah.surahNumber, ayah: ayah.number)),
      title: Text(
        'سورة ${match.surahName} · آية ${ArabicText.digits(ayah.number)}',
        style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 13, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(ayah.plainText, style: const TextStyle(fontSize: 16, height: 1.7)),
    );
  }
}
