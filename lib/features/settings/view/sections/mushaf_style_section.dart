import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/settings/app_settings_cubit.dart';
import '../../../../core/settings/app_settings_state.dart';
import '../../../quran/view/widgets/mushaf_style_picker.dart';
import 'settings_card.dart';

class MushafStyleSection extends StatelessWidget {
  const MushafStyleSection({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettingsCubit>().state;
    final hint = settings.readingMode == ReadingMode.verses
        ? 'هيظهر لما تختار «صفحات المصحف».'
        : switch (settings.mushafStyle) {
            MushafStyle.warif => 'نفس سطور المصحف المطبوع. لو عايز الخط أكبر، دوس «أ+» وإنت بتقرا.',
            MushafStyle.ornamented => 'نفس سطور المصحف المطبوع، جوه إطار مزخرف. لو عايز الخط أكبر، دوس «أ+» وإنت بتقرا.',
            MushafStyle.tajweed => 'ألوان بتوضّح أحكام التجويد، ومعناها مكتوب تحت الصفحة. الألوان للمساعدة، والأصل التلقّي عن شيخ.',
          };
    return SettingsCard(
      title: 'شكل صفحة المصحف',
      children: [
        const MushafStylePicker(),
        Text(hint, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13)),
      ],
    );
  }
}
