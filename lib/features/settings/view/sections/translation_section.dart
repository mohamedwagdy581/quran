import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/settings/app_settings_cubit.dart';
import '../../../translation/domain/translation.dart';
import 'settings_card.dart';

/// Language of the translation shown under each ayah, off by default.
class TranslationSection extends StatelessWidget {
  const TranslationSection({super.key});

  @override
  Widget build(BuildContext context) {
    final selected = context.select((AppSettingsCubit c) => c.state.translation);
    final muted = TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13);
    return SettingsCard(
      title: 'الترجمة',
      children: [
        Text('تظهر تحت كل آية في طريقة «آية آية»، وعند الضغط على آية في صفحات المصحف. وتُحمَّل من الإنترنت في المرة الأولى فقط.', style: muted),
        RadioGroup<Translation?>(
          groupValue: selected,
          onChanged: (t) => context.read<AppSettingsCubit>().setTranslation(t),
          child: Column(
            children: [
              for (final t in <Translation?>[null, ...Translation.values])
                RadioListTile<Translation?>(
                  value: t,
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(t?.language ?? 'بدون ترجمة', style: const TextStyle(fontSize: 15)),
                ),
            ],
          ),
        ),
        if (selected != null) Text(selected.credit, textDirection: TextDirection.ltr, style: muted.copyWith(fontSize: 12)),
      ],
    );
  }
}
