import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_shell.dart';
import '../../features/azkar/azkar_routes.dart';
import '../../features/azkar/view/pages/azkar_home_page.dart';
import '../../features/fasting/view/fasting_page.dart';
import '../../features/prayer/view/pages/prayer_home_page.dart';
import '../../features/guide/view/guide_page.dart';
import '../../features/home_widgets/data/home_widget_sync.dart';
import '../../features/khatma/view/pages/khatma_page.dart';
import '../../features/hijri/view/pages/date_converter_page.dart';
import '../../features/hijri/view/pages/hijri_page.dart';
import '../../features/prayer/view/pages/location_page.dart';
import '../../features/qibla/view/pages/mosques_page.dart';
import '../../features/qibla/view/pages/qibla_page.dart';
import '../../features/ramadan/view/pages/ramadan_page.dart';
import '../../features/zakat/view/pages/zakat_page.dart';
import '../../features/prayer/view/pages/prayer_settings_page.dart';
import '../../features/quran/view/pages/bookmarks_page.dart';
import '../../features/quran/view/pages/quran_home_page.dart';
import '../../features/quran/view/pages/reader_page.dart';
import '../../features/quran/view/pages/search_page.dart';
import '../../features/recitation/view/pages/downloads_page.dart';
import '../../features/seasonal/view/seasonal_alerts_page.dart';
import '../../features/sebha/view/pages/sebha_page.dart';
import '../../features/whats_new/whats_new_page.dart';
import '../../features/settings/view/pages/settings_page.dart';
import 'app_routes.dart';

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Four tabs keep their own navigation stack ([StatefulShellRoute]);
/// full-screen routes such as settings sit on the root navigator above them.
final appRouter = GoRouter(
  navigatorKey: _rootKey,
  initialLocation: AppRoutes.quran,
  // Home-screen widget taps arrive as `quranapp://open?to=/prayer` links.
  redirect: (_, state) => state.uri.scheme == 'quranapp' ? HomeWidgetSync.routeOf(state.uri) ?? AppRoutes.quran : null,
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
        _branch(AppRoutes.prayer, const PrayerHomePage(), children: [
          GoRoute(path: 'location', parentNavigatorKey: _rootKey, builder: (_, _) => const LocationPage()),
          GoRoute(path: 'settings', parentNavigatorKey: _rootKey, builder: (_, _) => const PrayerSettingsPage()),
          GoRoute(path: 'qibla', parentNavigatorKey: _rootKey, builder: (_, _) => const QiblaPage()),
          GoRoute(path: 'mosques', parentNavigatorKey: _rootKey, builder: (_, _) => const MosquesPage()),
          GoRoute(path: 'hijri', parentNavigatorKey: _rootKey, builder: (_, _) => const HijriPage(), routes: [
            GoRoute(path: 'convert', parentNavigatorKey: _rootKey, builder: (_, _) => const DateConverterPage()),
          ]),
          GoRoute(path: 'fasting', parentNavigatorKey: _rootKey, builder: (_, _) => const FastingPage()),
          GoRoute(path: 'ramadan', parentNavigatorKey: _rootKey, builder: (_, _) => const RamadanPage()),
          GoRoute(path: 'zakat', parentNavigatorKey: _rootKey, builder: (_, _) => const ZakatPage()),
        ]),
        _branch(AppRoutes.sebha, const SebhaPage()),
      ],
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const SettingsPage(),
      routes: [
        GoRoute(path: 'seasonal', builder: (_, _) => const SeasonalAlertsPage()),
        GoRoute(
          path: 'guide',
          builder: (_, state) => GuidePage(welcome: state.uri.queryParameters.containsKey('welcome')),
        ),
        GoRoute(path: 'whats-new', builder: (_, _) => const WhatsNewPage()),
      ],
    ),
  ],
);

StatefulShellBranch _branch(String path, Widget page, {List<RouteBase> children = const []}) =>
    StatefulShellBranch(
      routes: [GoRoute(path: path, builder: (context, state) => page, routes: children)],
    );
