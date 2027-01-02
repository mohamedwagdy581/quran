import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/utils/app_links.dart';
import '../../../prayer/domain/models/muezzin.dart';
import 'settings_card.dart';

/// Contact, rating, sharing, privacy, sources and the app version.
class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsCard(
      title: 'عن التطبيق',
      children: [
        _Item(icon: Icons.star_outline, title: 'تقييم التطبيق', onTap: AppLinks.rateApp),
        _Item(icon: Icons.share_outlined, title: 'مشاركة التطبيق', subtitle: 'الدال على الخير كفاعله', onTap: AppLinks.shareApp),
        if (AppLinks.hasWhatsapp)
          _Item(
            icon: Icons.chat_outlined,
            title: 'تواصل معنا عبر واتساب',
            subtitle: 'اقتراح أو مشكلة أو خطأ في نص',
            onTap: () => AppLinks.whatsapp(message: 'السلام عليكم، بخصوص تطبيق ${AppConfig.appName}: '),
          ),
        _Item(
          icon: Icons.mail_outline,
          title: 'راسلنا بالبريد الإلكتروني',
          subtitle: AppConfig.supportEmail,
          onTap: () => AppLinks.email(subject: AppConfig.appName),
        ),
        _Item(icon: Icons.privacy_tip_outlined, title: 'سياسة الخصوصية', onTap: () => AppLinks.openUrl(AppConfig.privacyPolicyUrl)),
        _Item(icon: Icons.menu_book_outlined, title: 'المصادر', onTap: () => _showSources(context)),
        const _Version(),
      ],
    );
  }

  static void _showSources(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const _SourcesSheet(),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({required this.icon, required this.title, required this.onTap, this.subtitle});

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

class _Version extends StatelessWidget {
  const _Version();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snap) {
        final v = snap.data;
        return Text(
          v == null ? '' : 'الإصدار ${v.version} (${v.buildNumber})',
          textAlign: TextAlign.center,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12),
        );
      },
    );
  }
}

class _SourcesSheet extends StatelessWidget {
  const _SourcesSheet();

  static final _sources = [
    ('نص المصحف وخطه', 'مجمع الملك فهد لطباعة المصحف الشريف — رواية حفص عن عاصم', null),
    ('التفسير', 'المختصر في تفسير القرآن الكريم — مركز تفسير للدراسات القرآنية، منشور على QuranEnc.com بدون تعديل', 'https://quranenc.com'),
    ('الترجمات', 'ترجمات معاني القرآن الكريم منشورة على QuranEnc.com بدون تعديل، ومع كل ترجمة اسمها وإصدارها', 'https://quranenc.com'),
    ('ألوان التجويد', 'بيانات الأحكام من مشروع quran-tajweed (رخصة CC BY 4.0)، مع مواءمتها لخط المصحف، والألوان من اختيارنا', 'https://github.com/cpfair/quran-tajweed'),
    ('التلاوات', 'تسجيلات آية آية من EveryAyah.com', 'https://everyayah.com'),
    if (Muezzin.supported)
      ('الأذان', 'تسجيلات المؤذنين من IslamHouse.com، منشورة بإذنهم وبدون تعديل', Muezzin.sourceUrl),
    ('مواقيت الصلاة', 'محسوبة على الهاتف بطرق الحساب المعتمدة (أم القرى، الهيئة المصرية، رابطة العالم الإسلامي وغيرها)', null),
    ('التاريخ الهجري', 'تقويم أم القرى، مع إمكانية تعديله يومًا أو يومين', null),
  ];

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant);
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Text('المصادر', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          for (final (title, body, url) in _sources)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(body, style: muted),
              trailing: url == null ? null : const Icon(Icons.open_in_new, size: 18),
              onTap: url == null ? null : () => AppLinks.openUrl(url),
            ),
          const SizedBox(height: 8),
          Text('إن وجدت خطأً في أي نص، فتواصل معنا فورًا لنصححه إن شاء الله.', style: muted),
        ],
      ),
    );
  }
}
