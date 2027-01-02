import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/app_di.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../../../core/ui/app_text.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../../../core/utils/relative_time.dart';
import '../cubit/bookmarks_cubit.dart';

class BookmarksPage extends StatelessWidget {
  const BookmarksPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BookmarksCubit(AppDI.quranRepo, AppDI.readingRepo)..load(),
      child: const _BookmarksView(),
    );
  }
}

class _BookmarksView extends StatelessWidget {
  const _BookmarksView();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BookmarksCubit>();
    final state = context.watch<BookmarksCubit>().state;
    final scheme = Theme.of(context).colorScheme;
    final last = state.lastRead;
    final section = TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600);

    Future<void> open(int s, int a) async {
      await context.push(AppRoutes.read(s, ayah: a));
      cubit.load();
    }

    return Scaffold(
      appBar: AppBar(title: const Text('العلامات وآخر قراءة')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text('آخر قراءة (تُحفظ تلقائيًا)', style: section),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: ListTile(
              leading: Icon(Icons.history, color: scheme.primary),
              title: Text(last == null
                  ? 'لم تبدأ القراءة بعد'
                  : 'سورة ${state.lastReadSurah} · آية ${ArabicText.digits(last.ref.ayah)}'),
              subtitle: last == null
                  ? null
                  : Text('صفحة ${ArabicText.digits(last.page)} · ${RelativeTime.ago(last.at)}'),
              onTap: last == null ? null : () => open(last.ref.surah, last.ref.ayah),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('العلامات (${ArabicText.digits(state.items.length)})', style: section),
          const SizedBox(height: AppSpacing.sm),
          if (state.items.isEmpty)
            Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                border: Border.all(color: scheme.outlineVariant),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                'لا توجد علامات بعد. اضغط على أي آية واختر «علامة».',
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            ),
          for (final item in state.items)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => open(item.ayah.surahNumber, item.ayah.number),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.lg, AppSpacing.sm, AppSpacing.xs, AppSpacing.md),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: AppSpacing.sm),
                                child: Text(
                                  'سورة ${item.surahName} · آية ${ArabicText.digits(item.ayah.number)}',
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                              Text(
                                item.ayah.text,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontFamily: AppText.quranFont, fontSize: 19, height: 1.9),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'حذف العلامة',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => cubit.remove(item.ayah.ref),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
