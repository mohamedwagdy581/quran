import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/app_di.dart';
import '../../../../core/routing/app_routes.dart';
import '../../data/flutter_compass_heading_source.dart';
import '../cubit/qibla_cubit.dart';
import '../cubit/qibla_state.dart';
import '../sections/qibla_compass_section.dart';
import '../sections/qibla_no_compass_section.dart';
import '../sections/qibla_no_location_section.dart';

class QiblaPage extends StatelessWidget {
  const QiblaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          QiblaCubit(location: () => AppDI.prayerRepo.location, headings: const FlutterCompassHeadingSource())..load(),
      child: const QiblaView(),
    );
  }
}

/// The qibla screen body; expects a [QiblaCubit] above it.
class QiblaView extends StatelessWidget {
  const QiblaView({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<QiblaCubit>().state;
    final place = s.location?.name;
    return BlocListener<QiblaCubit, QiblaState>(
      listenWhen: (a, b) => !a.aligned && b.aligned,
      listener: (_, _) => HapticFeedback.lightImpact(),
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('القبلة'),
              if (place != null) Text(place, style: const TextStyle(fontSize: 13, color: Colors.white70)),
            ],
          ),
        ),
        body: switch (s.status) {
          QiblaStatus.loading => const Center(child: CircularProgressIndicator()),
          QiblaStatus.noLocation => QiblaNoLocationSection(onPickLocation: () => _pickLocation(context)),
          QiblaStatus.noCompass => QiblaNoCompassSection(state: s),
          QiblaStatus.ready => QiblaCompassSection(state: s),
        },
      ),
    );
  }

  Future<void> _pickLocation(BuildContext context) async {
    final cubit = context.read<QiblaCubit>();
    await context.push(AppRoutes.prayerLocation);
    if (!cubit.isClosed) await cubit.load();
  }
}
