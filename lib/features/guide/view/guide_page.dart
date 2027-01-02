import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/settings/app_settings_cubit.dart';
import '../../../core/ui/app_spacing.dart';
import '../../../core/utils/arabic_text.dart';
import '../domain/guide_step.dart';

/// "How to use the app": one screenshot and a few tips at a time.
class GuidePage extends StatefulWidget {
  const GuidePage({super.key, this.welcome = false});

  /// Opened by itself the first time the app runs.
  final bool welcome;

  @override
  State<GuidePage> createState() => _GuidePageState();
}

class _GuidePageState extends State<GuidePage> {
  final _controller = PageController();
  int _at = 0;

  static const _steps = GuideStep.all;

  @override
  void initState() {
    super.initState();
    context.read<AppSettingsCubit>().markGuideSeen();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int to) => MediaQuery.disableAnimationsOf(context)
      ? _controller.jumpToPage(to)
      : _controller.animateToPage(to, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);

  @override
  Widget build(BuildContext context) {
    final last = _at == _steps.length - 1;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.welcome ? 'أهلًا بك في وارِف' : 'كيف تستخدم التطبيق'),
        actions: [
          if (widget.welcome && !last)
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Theme.of(context).appBarTheme.foregroundColor),
              onPressed: () => Navigator.maybePop(context),
              child: const Text('تخطٍّ'),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _steps.length,
                onPageChanged: (i) => setState(() => _at = i),
                itemBuilder: (_, i) => _Step(step: _steps[i]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton(onPressed: _at == 0 ? null : () => _go(_at - 1), child: const Text('السابق')),
                    ),
                  ),
                  Text('${ArabicText.digits(_at + 1)} من ${ArabicText.digits(_steps.length)}'),
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: FilledButton(
                        onPressed: last ? () => Navigator.maybePop(context) : () => _go(_at + 1),
                        child: Text(last ? 'تم' : 'التالي'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.step});

  final GuideStep step;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          spacing: AppSpacing.md,
          children: [
            Container(
              height: box.maxHeight * .58,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: theme.colorScheme.outlineVariant, width: 2),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(step.asset, fit: BoxFit.contain, excludeFromSemantics: true),
            ),
            Text(step.title, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
            for (final tip in step.tips)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.sm,
                children: [
                  Icon(Icons.check_circle_outline, size: 20, color: theme.colorScheme.primary),
                  Expanded(child: Text(tip, style: theme.textTheme.bodyLarge)),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
