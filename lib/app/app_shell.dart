import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Bottom navigation for the four main tabs.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const _tabs = [
    (icon: Icons.menu_book_outlined, active: Icons.menu_book, label: 'القرآن'),
    (icon: Icons.nights_stay_outlined, active: Icons.nights_stay, label: 'الأذكار'),
    (icon: Icons.mosque_outlined, active: Icons.mosque, label: 'الصلاة'),
    (icon: Icons.blur_circular_outlined, active: Icons.blur_circular, label: 'السبحة'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        // Tapping the current tab again returns it to its first screen.
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          for (final t in _tabs)
            NavigationDestination(
              icon: Icon(t.icon),
              selectedIcon: Icon(t.active),
              label: t.label,
            ),
        ],
      ),
    );
  }
}
