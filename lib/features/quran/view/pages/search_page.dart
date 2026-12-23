import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/app_di.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../domain/models/ayah_match.dart';
import '../cubit/search_cubit.dart';
import '../widgets/surah_tile.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => SearchCubit(AppDI.quranRepo), child: const _SearchView());
  }
}

class _SearchView extends StatelessWidget {
  const _SearchView();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SearchCubit>();
    final state = context.watch<SearchCubit>().state;
    final muted = TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant);
    final total = state.surahs.length + state.ayahs.length;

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
                hintText: 'اسم سورة أو كلمة من آية (من غير تشكيل)',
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
                child: Text(total == 0 ? 'مفيش نتايج' : '${ArabicText.digits(total)} نتيجة', style: muted),
              ),
            ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xl),
              itemCount: total,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, i) {
                final surahs = state.surahs;
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: i < surahs.length
                      ? SurahTile(surah: surahs[i], onTap: () => context.push(AppRoutes.read(surahs[i].number)))
                      : _AyahResult(state.ayahs[i - surahs.length]),
                );
              },
            ),
          ),
        ],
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
