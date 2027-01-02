import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../cubit/zakat_cubit.dart';
import '../sections/zakat_fitr_section.dart';
import '../sections/zakat_inputs_section.dart';
import '../sections/zakat_result_card.dart';

/// Zakat calculator screen (`/prayer/zakat`).
class ZakatPage extends StatelessWidget {
  const ZakatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => ZakatCubit(), child: const ZakatView());
  }
}

/// The calculator body; expects a [ZakatCubit] above it.
class ZakatView extends StatelessWidget {
  const ZakatView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('حاسبة الزكاة')),
      // A Column (not a lazy ListView) so text fields keep their text when
      // scrolled off screen.
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.lg,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md + 2, vertical: AppSpacing.md),
              decoration: BoxDecoration(color: scheme.surfaceContainerHigh, borderRadius: BorderRadius.circular(14)),
              child: const Text(
                'الزكاة ٢٫٥٪ من المال الذي مضت عليه سنة هجرية كاملة وهو بالغ النصاب. '
                'النصاب = قيمة ٨٥ غرامًا من الذهب عيار ٢٤. اكتب كل المبالغ بعملتك.',
                style: TextStyle(fontSize: 13, height: 1.8),
              ),
            ),
            const ZakatInputsSection(),
            const ZakatResultCard(),
            const ZakatFitrSection(),
            Text(
              'الحاسبة للتقريب · في الحالات الخاصة اسأل أهل العلم',
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
