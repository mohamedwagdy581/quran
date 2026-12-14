import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../routing/app_routes.dart';

/// App bar button that opens the settings screen.
class SettingsAction extends StatelessWidget {
  const SettingsAction({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: 'الإعدادات',
        icon: const Icon(Icons.tune),
        onPressed: () => context.push(AppRoutes.settings),
      );
}
