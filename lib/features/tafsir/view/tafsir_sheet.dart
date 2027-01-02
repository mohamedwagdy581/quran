import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_di.dart';
import '../../../core/ui/app_spacing.dart';
import '../../../core/ui/app_text.dart';
import '../../../core/utils/arabic_text.dart';
import '../../quran/domain/models/ayah.dart';
import '../domain/tafsir_repo.dart';

/// Tafsir of one ayah, with the source credited as QuranEnc requires.
class TafsirSheet extends StatefulWidget {
  const TafsirSheet({super.key, required this.ayah, required this.surahName});

  final Ayah ayah;
  final String surahName;

  static Future<void> show(BuildContext context, Ayah ayah, String surahName) => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => TafsirSheet(ayah: ayah, surahName: surahName),
      );

  @override
  State<TafsirSheet> createState() => _TafsirSheetState();
}

class _TafsirSheetState extends State<TafsirSheet> {
  late Future<Map<int, String>> _future = AppDI.tafsirRepo.surah(widget.ayah.surahNumber);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant, fontSize: 12);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: .6,
      maxChildSize: .92,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
        children: [
          Text('تفسير · سورة ${widget.surahName} · آية ${ArabicText.digits(widget.ayah.number)}',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(widget.ayah.text, style: const TextStyle(fontFamily: AppText.quranFont, fontSize: 22, height: 1.9)),
          ),
          const SizedBox(height: AppSpacing.md),
          FutureBuilder<Map<int, String>>(
            future: _future,
            builder: (context, snap) {
              if (snap.hasError) {
                return Column(spacing: AppSpacing.sm, children: [
                  Icon(Icons.wifi_off, color: scheme.onSurfaceVariant),
                  const Text('يُحمَّل التفسير من الإنترنت في المرة الأولى فقط. تأكد من اتصالك وحاول مرة أخرى.', textAlign: TextAlign.center),
                  FilledButton.tonal(
                    onPressed: () => setState(() => _future = AppDI.tafsirRepo.surah(widget.ayah.surahNumber)),
                    child: const Text('حاول مرة أخرى'),
                  ),
                ]);
              }
              if (!snap.hasData) {
                return const Padding(padding: EdgeInsets.all(AppSpacing.xl), child: Center(child: CircularProgressIndicator()));
              }
              final text = snap.data![widget.ayah.number] ?? 'التفسير غير متاح لهذه الآية.';
              return SelectableText(text, style: const TextStyle(fontSize: 17, height: 1.9));
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          const Divider(),
          Text('${TafsirRepo.title} — ${TafsirRepo.author}', style: muted),
          Text('المصدر: موسوعة القرآن الكريم ${TafsirRepo.source} (الإصدار ${TafsirRepo.version})', style: muted),
        ],
      ),
    );
  }
}
