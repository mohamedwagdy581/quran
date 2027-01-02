import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ui/app_spacing.dart';
import 'release.dart';

/// The additions of each version, newest first, with a button to try them.
class WhatsNewPage extends StatelessWidget {
  const WhatsNewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('الجديد في وارِف')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          for (final release in Release.all) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text('الإصدار ${release.version}', style: TextStyle(color: scheme.onSurfaceVariant)),
            ),
            for (final n in release.items)
              Card(
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.lg,
                    children: [
                      Icon(n.icon, color: scheme.primary, size: 28),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: AppSpacing.xs,
                          children: [
                            Text(n.title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                            Text(n.text, style: theme.textTheme.bodyMedium),
                            if (n.route case final route?)
                              Semantics(
                                label: n.title,
                                child: FilledButton.tonal(
                                  onPressed: () => context.push(route),
                                  child: const Text('جرّبها'),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.md),
          child: FilledButton(onPressed: () => Navigator.maybePop(context), child: const Text('متابعة')),
        ),
      ),
    );
  }
}
