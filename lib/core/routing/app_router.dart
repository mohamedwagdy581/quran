import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_shell.dart';
import '../../features/azkar/azkar_routes.dart';
import '../../features/azkar/view/pages/azkar_home_page.dart';
import '../../features/prayer/view/pages/prayer_home_page.dart';
import '../../features/khatma/view/pages/khatma_page.dart';
import '../../features/quran/view/pages/bookmarks_page.dart';
import '../../features/quran/view/pages/quran_home_page.dart';
import '../../features/quran/view/pages/reader_page.dart';
import '../../features/quran/view/pages/search_page.dart';
import '../../features/recitation/view/pages/downloads_page.dart';
import '../../features/sebha/view/pages/sebha_page.dart';
import '../../features/settings/view/pages/settings_page.dart';
import 'app_routes.dart';

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Four tabs keep their own navigation stack ([StatefulShellRoute]);
/// full-screen routes such as settings sit on the root navigator above them.
final appRouter = GoRouter(
  navigatorKey: _rootKey,
  initialLocation: AppRoutes.quran,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(shell: shell),
      branches: [
        _branch(AppRoutes.quran, const QuranHomePage(), children: [
          // Reader, search and bookmarks cover the tab bar.
          GoRoute(
            path: 'read/:surah',
            parentNavigatorKey: _rootKey,
            builder: (context, state) => ReaderPage(
              surah: int.tryParse(state.pathParameters['surah'] ?? '') ?? 1,
              ayah: int.tryParse(state.uri.queryParameters['ayah'] ?? ''),
            ),
          ),
          GoRoute(path: 'search', parentNavigatorKey: _rootKey, builder: (_, _) => const SearchPage()),
          GoRoute(path: 'bookmarks', parentNavigatorKey: _rootKey, builder: (_, _) => const BookmarksPage()),
          GoRoute(path: 'khatma', parentNavigatorKey: _rootKey, builder: (_, _) => const KhatmaPage()),
          GoRoute(
            path: 'page/:page',
            parentNavigatorKey: _rootKey,
            builder: (context, state) => ReaderPage.atPage(int.tryParse(state.pathParameters['page'] ?? '') ?? 1),
          ),
          GoRoute(path: 'downloads', parentNavigatorKey: _rootKey, builder: (_, _) => const DownloadsPage()),
        ]),
        _branch(AppRoutes.azkar, const AzkarHomePage(), children: azkarChildRoutes),
        _branch(AppRoutes.prayer, const PrayerHomePage()),
        _branch(AppRoutes.sebha, const SebhaPage()),
      ],
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const SettingsPage(),
    ),
  ],
);

StatefulShellBranch _branch(String path, Widget page, {List<RouteBase> children = const []}) =>
    StatefulShellBranch(
      routes: [GoRoute(path: path, builder: (context, state) => page, routes: children)],
    );
