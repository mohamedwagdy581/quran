import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';

/// Titled card used by every settings section.
class SettingsCard extends StatelessWidget {
  const SettingsCard({super.key, required this.title, required this.children, this.trailing});

  final String title;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
                ?trailing,
              ],
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}
