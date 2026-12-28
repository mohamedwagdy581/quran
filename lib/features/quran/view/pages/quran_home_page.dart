import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/app_di.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/ui/app_data_state.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/widgets/settings_action.dart';
import '../../../guide/view/guide_invite.dart';
import '../../../khatma/view/widgets/khatma_home_card.dart';
import '../cubit/quran_index_cubit.dart';
import '../cubit/quran_index_state.dart';
import '../sections/continue_reading_card.dart';
import '../widgets/go_to_sheet.dart';
import '../widgets/juz_tile.dart';
import '../widgets/surah_tile.dart';

class QuranHomePage extends StatelessWidget {
  const QuranHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => QuranIndexCubit(AppDI.quranRepo, AppDI.readingRepo)..load(),
      child: const _QuranHomeView(),
    );
  }
}

class _QuranHomeView extends StatelessWidget {
  const _QuranHomeView();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<QuranIndexCubit>();
    final state = context.watch<QuranIndexCubit>().state;

    Future<void> open(String location) async {
      await context.push(location);
      cubit.refreshLastRead();
    }

    void read(int surah, int? ayah) => open(AppRoutes.read(surah, ayah: ayah));

    return Scaffold(
      appBar: AppBar(
        title: const Text('القرآن الكريم'),
        actions: [
          IconButton(tooltip: 'بحث', icon: const Icon(Icons.search), onPressed: () => open(AppRoutes.quranSearch)),
          IconButton(
            tooltip: 'العلامات',
            icon: const Icon(Icons.bookmarks_outlined),
            onPressed: () => open(AppRoutes.quranBookmarks),
          ),
          const SettingsAction(),
        ],
      ),
      body: AppDataRegion(
        loading: state.status == LoadStatus.loading || state.status == LoadStatus.initial,
        error: state.status == LoadStatus.failure ? 'حصلت مشكلة في تحميل المصحف' : null,
        onRetry: cubit.load,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              sliver: SliverList.list(
                children: [
                  const GuideInvite(),
                  ContinueReadingCard(onOpen: read),
                  const SizedBox(height: AppSpacing.md),
                  const KhatmaHomeCard(),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    spacing: AppSpacing.sm,
                    children: [
                      Expanded(
                        child: SegmentedButton<IndexTab>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(value: IndexTab.surahs, label: Text('السور')),
                            ButtonSegment(value: IndexTab.juz, label: Text('الأجزاء')),
                          ],
                          selected: {state.tab},
                          onSelectionChanged: (s) => cubit.selectTab(s.first),
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'اذهب لصفحة أو جزء',
                        icon: const Icon(Icons.find_in_page_outlined),
                        onPressed: () => GoToSheet.show(
                          context,
                          onPage: (p) => open(AppRoutes.readPage(p)),
                          onJuz: (j) => read(j.surahNumber, j.ayahNumber),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (state.tab == IndexTab.surahs)
              SliverList.builder(
                itemCount: state.surahs.length,
                itemBuilder: (_, i) =>
                    SurahTile(surah: state.surahs[i], onTap: () => read(state.surahs[i].number, null)),
              )
            else
              SliverList.builder(
                itemCount: state.juz.length,
                itemBuilder: (_, i) {
                  final j = state.juz[i];
                  return JuzTile(juz: j, onTap: () => read(j.surahNumber, j.ayahNumber));
                },
              ),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
          ],
        ),
      ),
    );
  }
}
