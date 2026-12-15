import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/settings/app_settings_cubit.dart';
import '../../../../core/ui/app_data_state.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../../../core/ui/feedback/app_snackbar.dart';
import '../../../../core/utils/load_status.dart';
import '../cubit/zikr_reader_cubit.dart';
import '../cubit/zikr_reader_state.dart';
import '../widgets/azkar_fonts.dart';
import '../widgets/reader_progress_bar.dart';
import '../widgets/source_note.dart';
import '../widgets/zikr_card.dart';

class ZikrReaderSection extends StatelessWidget {
  const ZikrReaderSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ZikrReaderCubit>();
    final fontSize = context.select(
      (AppSettingsCubit c) => c.state.quranFontSize,
    );
    final style = AzkarFonts.zikr(fontSize);
    return BlocConsumer<ZikrReaderCubit, ZikrReaderState>(
      listenWhen: (prev, curr) =>
          prev.status == LoadStatus.success &&
          !prev.isComplete &&
          curr.isComplete,
      listener: (context, _) => AppSnackbar.show(context, 'تقبّل الله منك ✓'),
      builder: (context, state) {
        final category = state.category;
        return AppDataRegion(
          loading:
              state.status == LoadStatus.loading ||
              state.status == LoadStatus.initial,
          error: state.error,
          onRetry: cubit.load,
          empty: category != null && category.items.isEmpty,
          child: category == null
              ? const SizedBox.shrink()
              : ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount: category.items.length + 2,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      return ReaderProgressBar(
                        done: state.done,
                        total: state.total,
                        onReset: cubit.reset,
                      );
                    }
                    if (i == category.items.length + 1) {
                      final source = category.source;
                      return source == null
                          ? const SizedBox.shrink()
                          : SourceNote(source);
                    }
                    final index = i - 1;
                    final zikr = category.items[index];
                    return ZikrCard(
                      text: zikr.text,
                      count: zikr.count,
                      left: state.left[index],
                      textStyle: style,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        cubit.tap(index);
                      },
                    );
                  },
                ),
        );
      },
    );
  }
}
