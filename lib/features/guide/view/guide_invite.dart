import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/settings/app_settings_cubit.dart';
import '../../../core/ui/app_spacing.dart';

/// Card on the first screen that offers the guide until it is opened or closed.
class GuideInvite extends StatelessWidget {
  const GuideInvite({super.key});

  @override
  Widget build(BuildContext context) {
    if (context.select((AppSettingsCubit c) => c.state.guideSeen)) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Card(
        margin: EdgeInsets.zero,
        color: scheme.tertiaryContainer,
        child: ListTile(
          contentPadding: const EdgeInsetsDirectional.only(start: AppSpacing.lg, end: AppSpacing.xs),
          leading: Icon(Icons.waving_hand_outlined, color: scheme.onTertiaryContainer),
          title: const Text('أول مرة مع وارِف؟', style: TextStyle(fontWeight: FontWeight.w700)),
          subtitle: const Text('جولة سريعة بالصور في كل ما يقدّمه التطبيق'),
          textColor: scheme.onTertiaryContainer,
          trailing: IconButton(
            tooltip: 'إخفاء',
            icon: const Icon(Icons.close),
            onPressed: context.read<AppSettingsCubit>().markGuideSeen,
          ),
          onTap: () => context.push(AppRoutes.guide),
        ),
      ),
    );
  }
}
