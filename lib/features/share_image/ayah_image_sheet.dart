import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/config/app_config.dart';
import '../../core/ui/app_spacing.dart';
import '../../core/ui/app_text.dart';
import '../../core/utils/arabic_text.dart';
import '../quran/domain/models/ayah.dart';

/// Background styles for the shared card.
enum CardStyle {
  paper(Color(0xFFFDF7E6), Color(0xFF1F2A22), Color(0xFF9A6B17)),
  green(Color(0xFF1F4D2E), Color(0xFFFDF7E6), Color(0xFFD9B061)),
  night(Color(0xFF14241A), Color(0xFFF1EEDF), Color(0xFFD9B061)),
  sand(Color(0xFFF1E2C4), Color(0xFF3A2A12), Color(0xFF7A4E0E));

  const CardStyle(this.bg, this.fg, this.accent);
  final Color bg, fg, accent;
}

/// Preview + share of an ayah as a picture.
class AyahImageSheet extends StatefulWidget {
  const AyahImageSheet({super.key, required this.ayah, required this.surahName});

  final Ayah ayah;
  final String surahName;

  static Future<void> show(BuildContext context, Ayah ayah, String surahName) => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => AyahImageSheet(ayah: ayah, surahName: surahName),
      );

  @override
  State<AyahImageSheet> createState() => _AyahImageSheetState();
}

class _AyahImageSheetState extends State<AyahImageSheet> {
  final _key = GlobalKey();
  var _style = CardStyle.green;
  var _busy = false;

  Future<void> _share() async {
    setState(() => _busy = true);
    try {
      final boundary = _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/ayah_${widget.ayah.surahNumber}_${widget.ayah.number}.png');
      await file.writeAsBytes(data!.buffer.asUint8List(), flush: true);
      await SharePlus.instance.share(ShareParams(
        files: [XFile(file.path, mimeType: 'image/png')],
        text: '[سورة ${widget.surahName}: ${ArabicText.digits(widget.ayah.number)}]',
      ));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            const Text('مشاركة الآية كصورة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            RepaintBoundary(key: _key, child: AyahCard(ayah: widget.ayah, surahName: widget.surahName, style: _style)),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: AppSpacing.md,
              children: [
                for (final s in CardStyle.values)
                  GestureDetector(
                    onTap: () => setState(() => _style = s),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: s.bg,
                        shape: BoxShape.circle,
                        border: Border.all(color: s == _style ? scheme.primary : scheme.outlineVariant, width: s == _style ? 3 : 1),
                      ),
                    ),
                  ),
              ],
            ),
            FilledButton.icon(
              onPressed: _busy ? null : _share,
              icon: const Icon(Icons.ios_share),
              label: const Text('مشاركة الصورة'),
            ),
          ],
        ),
      ),
    );
  }
}

/// The picture itself.
class AyahCard extends StatelessWidget {
  const AyahCard({super.key, required this.ayah, required this.surahName, required this.style});

  final Ayah ayah;
  final String surahName;
  final CardStyle style;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 18),
      decoration: BoxDecoration(color: style.bg, borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: style.accent.withValues(alpha: .7), width: 1.2),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              ayah.text,
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: AppText.quranFont, fontSize: 24, height: 2, color: style.fg),
            ),
            const SizedBox(height: 10),
            Text('سورة $surahName · آية ${ArabicText.digits(ayah.number)}',
                style: TextStyle(color: style.accent, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(AppConfig.appName, style: TextStyle(color: style.fg.withValues(alpha: .6), fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
