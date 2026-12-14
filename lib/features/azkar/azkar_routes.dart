import 'package:go_router/go_router.dart';

import 'domain/models/azkar_collection.dart';
import 'view/pages/asmaa_allah_page.dart';
import 'view/pages/chapter_list_page.dart';
import 'view/pages/mobashar_detail_page.dart';
import 'view/pages/mobasharon_page.dart';
import 'view/pages/quran_duas_page.dart';
import 'view/pages/ruqyah_page.dart';
import 'view/pages/sadaka_page.dart';
import 'view/pages/zikr_reader_page.dart';

/// Sub-pages of the azkar tab, attached as children of `/azkar`.
/// Locations are built with `AzkarPaths`.
final List<RouteBase> azkarChildRoutes = [
  GoRoute(
    path: 'list',
    builder: (context, state) => const ChapterListPage(collection: AzkarCollection.muslim),
  ),
  GoRoute(
    path: 'section/:key',
    builder: (context, state) => ChapterListPage(
      collection:
          AzkarCollection.fromKey(state.pathParameters['key']!) ?? AzkarCollection.situational,
    ),
  ),
  GoRoute(
    path: 'category/:id',
    builder: (context, state) => ZikrReaderPage(categoryId: state.pathParameters['id']!),
  ),
  GoRoute(path: 'quran-duas', builder: (context, state) => const QuranDuasPage()),
  GoRoute(path: 'ruqyah', builder: (context, state) => const RuqyahPage()),
  GoRoute(path: 'names', builder: (context, state) => const AsmaaAllahPage()),
  GoRoute(
    path: 'mobasharon',
    builder: (context, state) => const MobasharonPage(),
    routes: [
      GoRoute(
        path: ':index',
        builder: (context, state) =>
            MobasharDetailPage(index: int.tryParse(state.pathParameters['index']!) ?? -1),
      ),
    ],
  ),
  GoRoute(path: 'sadaka', builder: (context, state) => const SadakaPage()),
];
