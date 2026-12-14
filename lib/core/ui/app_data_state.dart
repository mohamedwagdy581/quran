import 'package:material_ui/material_ui.dart';

import 'app_spacing.dart';

/// Shows loading / error / empty states around [child], so every list screen
/// handles them the same way.
class AppDataRegion extends StatelessWidget {
  const AppDataRegion({
    super.key,
    required this.loading,
    required this.child,
    this.error,
    this.empty = false,
    this.emptyMessage = 'لا توجد بيانات',
    this.onRetry,
  });

  final bool loading;
  final String? error;
  final bool empty;
  final String emptyMessage;
  final VoidCallback? onRetry;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (error != null) {
      return _Message(
        icon: Icons.error_outline,
        message: error!,
        action: onRetry == null
            ? null
            : FilledButton.tonal(
                onPressed: onRetry,
                child: const Text('إعادة المحاولة'),
              ),
      );
    }
    if (empty) return _Message(icon: Icons.inbox_outlined, message: emptyMessage);
    return child;
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.message, this.action});

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(height: AppSpacing.md),
            Text(message, textAlign: TextAlign.center, style: TextStyle(color: color)),
            if (action != null) ...[
              const SizedBox(height: AppSpacing.lg),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
