import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_data_state.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../../../core/utils/load_status.dart';
import '../../azkar_paths.dart';
import '../../domain/models/azkar_collection.dart';
import '../cubit/chapter_list_cubit.dart';
import '../cubit/chapter_list_state.dart';
import '../widgets/nav_row_card.dart';
import '../widgets/source_note.dart';

class ChapterListSection extends StatelessWidget {
  const ChapterListSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ChapterListCubit>();
    final searchable = cubit.collection != AzkarCollection.muslim;
    return BlocBuilder<ChapterListCubit, ChapterListState>(
      builder: (context, state) {
        final list = state.visible;
        return Column(
          children: [
            if (searchable)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  0,
                ),
                child: SearchBar(
                  hintText: 'ابحث في ${cubit.collection.title}',
                  leading: const Icon(Icons.search),
                  elevation: const WidgetStatePropertyAll(0),
                  onChanged: cubit.search,
                ),
              ),
            Expanded(
              child: AppDataRegion(
                loading:
                    state.status == LoadStatus.loading ||
                    state.status == LoadStatus.initial,
                error: state.error,
                onRetry: cubit.load,
                empty: list.isEmpty,
                emptyMessage: state.query.isEmpty
                    ? 'لا توجد بيانات'
                    : 'لا توجد نتائج',
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount: list.length + (searchable ? 1 : 0),
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm + 2),
                  itemBuilder: (context, i) {
                    if (i == list.length) return const SourceNote('حصن المسلم');
                    final c = list[i];
                    return NavRowCard(
                      title: c.title,
                      subtitle: '${ArabicText.digits(c.total)} ذكر',
                      onTap: () => context.push(AzkarPaths.category(c.id)),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
