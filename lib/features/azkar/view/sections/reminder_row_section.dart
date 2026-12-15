import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../azkar_paths.dart';
import '../widgets/nav_row_card.dart';

/// Shortcut to the reminder times, which live in the settings screen.
class ReminderRowSection extends StatelessWidget {
  const ReminderRowSection({super.key});

  @override
  Widget build(BuildContext context) {
    return NavRowCard(
      leading: Icon(
        Icons.notifications_outlined,
        color: Theme.of(context).colorScheme.primary,
      ),
      title: 'تذكير بالأذكار',
      subtitle: 'اضبط تذكير أذكار الصباح والمساء من الإعدادات',
      onTap: () => context.push(AzkarPaths.settings),
    );
  }
}
