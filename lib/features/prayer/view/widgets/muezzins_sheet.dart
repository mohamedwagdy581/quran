import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/app_links.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../domain/models/muezzin.dart';
import '../cubit/prayer_settings_cubit.dart';

/// Choose a muezzin: listen first, then tap to use (downloaded once).
class MuezzinsSheet extends StatelessWidget {
  const MuezzinsSheet({super.key, required this.fajr});

  /// Choosing for Fajr only.
  final bool fajr;

  static Future<void> show(BuildContext context, {required bool fajr}) async {
    final cubit = context.read<PrayerSettingsCubit>();
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => BlocProvider.value(value: cubit, child: MuezzinsSheet(fajr: fajr)),
    );
    await cubit.stopListening();
  }

  static String size(int bytes) {
    final mb = (bytes / 1e6).toStringAsFixed(1).split('.');
    return '${ArabicText.digits(int.parse(mb[0]))}٫${ArabicText.digits(int.parse(mb[1]))} ميغابايت';
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PrayerSettingsCubit>();
    final s = context.watch<PrayerSettingsCubit>().state;
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant, fontSize: 13);
    final groups = fajr ? [MuezzinGroup.fajr] : MuezzinGroup.values.where((g) => g != MuezzinGroup.fajr);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: fajr ? .6 : .8,
      maxChildSize: .92,
      builder: (context, scroll) => Column(
        children: [
          Expanded(
            child: ListView(
              controller: scroll,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              children: [
                Text(fajr ? 'أذان الفجر' : 'المؤذن', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                Text('اضغط على الاسم لاختياره. يُحمَّل مرة واحدة ثم يعمل دون إنترنت.', style: muted),
                if (s.soundFailed)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text('تعذّر الوصول إلى التسجيل. تأكد من اتصالك بالإنترنت وحاول مرة أخرى.',
                        style: TextStyle(color: scheme.error)),
                  ),
                const SizedBox(height: AppSpacing.sm),
                if (fajr)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    selected: s.adhan.fajrMuezzinId == null,
                    leading: _Mark(selected: s.adhan.fajrMuezzinId == null),
                    title: const Text('نفس المؤذن'),
                    subtitle: Text(s.adhan.muezzin().name),
                    onTap: () => cubit.selectMuezzin(null, fajr: true),
                  )
                else
                  _MuezzinTile(Muezzin.bundled, fajr: false),
                for (final g in groups) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.md),
                    child: Text(g.label, style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w700)),
                  ),
                  for (final m in Muezzin.all.where((m) => m.group == g && !m.isBundled)) _MuezzinTile(m, fajr: fajr),
                ],
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: TextButton.icon(
              onPressed: () => AppLinks.openUrl(Muezzin.sourceUrl),
              icon: const Icon(Icons.open_in_new, size: 16),
              label: const Text('المصدر: ${Muezzin.source}'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) => Icon(selected ? Icons.check_circle : Icons.circle_outlined);
}

class _MuezzinTile extends StatelessWidget {
  const _MuezzinTile(this.m, {required this.fajr});

  final Muezzin m;
  final bool fajr;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PrayerSettingsCubit>();
    final s = context.watch<PrayerSettingsCubit>().state;
    final a = s.adhan;
    final downloaded = a.downloads.containsKey(m.id);
    final available = a.isAvailable(m);
    final progress = s.progress[m.id];
    final selected = fajr ? a.fajrMuezzinId == m.id : a.muezzin().id == m.id;
    final listening = s.listening == m.id;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      selected: selected,
      // Downloads need Android 10+, like the user's own file.
      enabled: available || s.customSupported,
      leading: progress != null
          ? SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(value: progress == 0 ? null : progress, strokeWidth: 3),
            )
          : available
          ? _Mark(selected: selected)
          : const Icon(Icons.download_outlined),
      title: Text(m.name),
      subtitle: Text(
        progress != null
            ? 'جارٍ التحميل…'
            : m.isBundled
            ? '${m.group.label} · مضمّن في التطبيق'
            : downloaded
            ? 'محمَّل · يعمل دون إنترنت'
            : s.customSupported
            ? MuezzinsSheet.size(m.bytes)
            : 'يتطلب Android 10 أو أحدث',
      ),
      onTap: progress != null ? null : () => cubit.selectMuezzin(m, fajr: fajr),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (downloaded)
            IconButton(
              tooltip: 'حذف ${m.name}',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => cubit.deleteMuezzin(m),
            ),
          IconButton(
            tooltip: listening ? 'إيقاف ${m.name}' : 'استماع إلى ${m.name}',
            icon: Icon(listening ? Icons.stop_circle_outlined : Icons.play_circle_outline),
            onPressed: () => cubit.toggleListen(m),
          ),
        ],
      ),
    );
  }
}
