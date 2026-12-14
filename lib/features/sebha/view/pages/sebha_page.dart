import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/widgets/settings_action.dart';
import '../../sebha_di.dart';
import '../cubit/sebha_cubit.dart';
import '../cubit/sebha_state.dart';
import '../sections/actions_section.dart';
import '../sections/counter_section.dart';
import '../sections/phrases_section.dart';
import '../sections/stats_section.dart';
import '../sections/targets_section.dart';

class SebhaPage extends StatelessWidget {
  const SebhaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SebhaCubit(SebhaDI.repo)..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text('السبحة'), actions: const [SettingsAction()]),
        body: BlocBuilder<SebhaCubit, SebhaState>(
          builder: (context, state) => switch (state.status) {
            LoadStatus.success => _SebhaBody(state: state),
            LoadStatus.failure => const Center(child: Text('تعذّر تحميل السبحة')),
            _ => const Center(child: CircularProgressIndicator()),
          },
        ),
      ),
    );
  }
}

class _SebhaBody extends StatelessWidget {
  const _SebhaBody({required this.state});

  final SebhaState state;

  /// Generous bottom space so the last rows are never right on top of the
  /// bottom navigation bar (avoids hitting a tab by mistake).
  static const _bottomPadding = AppSpacing.xxl + AppSpacing.xl;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        _bottomPadding,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            spacing: AppSpacing.lg,
            children: [
              PhrasesSection(state: state),
              CounterSection(state: state),
              TargetsSection(target: state.target),
              StatsSection(stats: state.stats),
              const ActionsSection(),
            ],
          ),
        ),
      ),
    );
  }
}
