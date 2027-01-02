import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../domain/models/reciter.dart';
import '../cubit/recitation_cubit.dart';

/// Pick the reciter; also the way into downloads.
class RecitersSheet extends StatelessWidget {
  const RecitersSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => BlocProvider.value(value: context.read<RecitationCubit>(), child: const RecitersSheet()),
      );

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RecitationCubit>();
    final selected = context.select((RecitationCubit c) => c.state.reciter);
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .75),
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(title: Text('اختيار القارئ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
            for (final r in Reciter.all)
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: r == selected ? scheme.primary : scheme.surfaceContainerHighest,
                  child: Icon(Icons.record_voice_over, color: r == selected ? scheme.onPrimary : scheme.onSurfaceVariant),
                ),
                title: Text(r.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(r.style),
                trailing: r == selected ? Icon(Icons.check_circle, color: scheme.primary) : null,
                onTap: () {
                  cubit.setReciter(r);
                  Navigator.of(context).pop();
                },
              ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.download_for_offline_outlined),
              title: const Text('التحميلات (استماع دون إنترنت)'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).pop();
                context.push(AppRoutes.downloads);
              },
            ),
          ],
        ),
      ),
    );
  }
}
