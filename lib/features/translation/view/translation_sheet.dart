import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_di.dart';
import '../../../core/ui/app_spacing.dart';
import '../../../core/ui/app_text.dart';
import '../../../core/utils/arabic_text.dart';
import '../../quran/domain/models/ayah.dart';
import '../domain/translation.dart';
import '../domain/translation_repo.dart';

/// Translation of one ayah with its footnotes, credited as QuranEnc requires.
class TranslationSheet extends StatefulWidget {
  const TranslationSheet({
    super.key,
    required this.ayah,
    required this.surahName,
    required this.translation,
    this.repo,
  });

  final Ayah ayah;
  final String surahName;
  final Translation translation;

  /// Defaults to `AppDI.translationRepo`.
  final TranslationRepo? repo;

  static Future<void> show(BuildContext context, Ayah ayah, String surahName, Translation translation) =>
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => TranslationSheet(ayah: ayah, surahName: surahName, translation: translation),
      );

  @override
  State<TranslationSheet> createState() => _TranslationSheetState();
}

class _TranslationSheetState extends State<TranslationSheet> {
  late Future<Map<int, AyahTranslation>> _future = _load();

  Future<Map<int, AyahTranslation>> _load() =>
      (widget.repo ?? AppDI.translationRepo).surah(widget.translation, widget.ayah.surahNumber);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant, fontSize: 12);
    final direction = widget.translation.direction;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: .6,
      maxChildSize: .92,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
        children: [
          Text('ترجمة · سورة ${widget.surahName} · آية ${ArabicText.digits(widget.ayah.number)}',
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
          FutureBuilder<Map<int, AyahTranslation>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Padding(padding: EdgeInsets.all(AppSpacing.xl), child: Center(child: CircularProgressIndicator()));
              }
              if (snap.hasError) {
                return Column(spacing: AppSpacing.sm, children: [
                  Icon(Icons.wifi_off, color: scheme.onSurfaceVariant),
                  const Text('تُحمَّل الترجمة من الإنترنت في المرة الأولى فقط. تأكد من اتصالك وحاول مرة أخرى.', textAlign: TextAlign.center),
                  FilledButton.tonal(
                    onPressed: () => setState(() {
                      _future = _load();
                    }),
                    child: const Text('حاول مرة أخرى'),
                  ),
                ]);
              }
              final ayah = snap.data![widget.ayah.number];
              if (ayah == null) return const Text('الترجمة غير متاحة لهذه الآية.');
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.md,
                children: [
                  SelectableText(ayah.text, textDirection: direction, style: const TextStyle(fontSize: 17, height: 1.6)),
                  if (ayah.footnotes.isNotEmpty)
                    SelectableText(
                      ayah.footnotes,
                      textDirection: direction,
                      style: TextStyle(fontSize: 14, height: 1.6, color: scheme.onSurfaceVariant),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          const Divider(),
          Text(widget.translation.credit, textDirection: TextDirection.ltr, style: muted),
        ],
      ),
    );
  }
}
