import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../../../core/ui/feedback/app_snackbar.dart';
import '../../../../core/utils/app_links.dart';
import '../../domain/maps_urls.dart';

/// Opens a URL; true when something handled it.
typedef UrlOpener = Future<bool> Function(String url);

class MosquesPage extends StatelessWidget {
  const MosquesPage({super.key});

  @override
  Widget build(BuildContext context) => const MosquesView(openUrl: AppLinks.openUrl);
}

/// Nearest mosque: we don't have a places API, so Google Maps lists real
/// mosques around the phone. No made-up names or distances here.
class MosquesView extends StatelessWidget {
  const MosquesView({super.key, required this.openUrl});

  static const nearbyLabel = 'افتح المساجد القريبة في جوجل ماب';
  static const haramLabel = 'اتجاهات للمسجد الحرام';
  static const failMessage = 'مقدرناش نفتح الخريطة. اتأكد إن فيه متصفح أو جوجل ماب على الموبايل';

  final UrlOpener openUrl;

  Future<void> _open(BuildContext context, String url) async {
    var ok = false;
    try {
      ok = await openUrl(url);
    } catch (_) {
      ok = false;
    }
    if (!ok && context.mounted) AppSnackbar.show(context, failMessage);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('أقرب مسجد')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Card(
            color: scheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.md,
                children: [
                  Icon(Icons.mosque, size: 36, color: scheme.onPrimaryContainer),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.xs,
                      children: [
                        Text(
                          'دوّر على أقرب مسجد ليك',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: scheme.onPrimaryContainer),
                        ),
                        Text(
                          'هنفتحلك جوجل ماب على المساجد اللي حواليك، وتقدر تشوف المسافة والاتجاهات ومواعيد الفتح.',
                          style: TextStyle(color: scheme.onPrimaryContainer),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
            onPressed: () => _open(context, MapsUrls.nearbyMosques()),
            icon: const Icon(Icons.map_outlined),
            label: const Text(nearbyLabel, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: () => _open(context, MapsUrls.directionsToHaram()),
            icon: const Icon(Icons.directions_outlined),
            label: const Text(haramLabel),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.sm,
            children: [
              Icon(Icons.info_outline, size: 18, color: scheme.onSurfaceVariant),
              Expanded(
                child: Text(
                  'الخريطة بتعرض مساجد حقيقية قريبة منك حسب موقع الموبايل. لو مش ظاهرة، شغّل الـ Location واسمح لجوجل ماب يستخدمه.',
                  style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
