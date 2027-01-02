import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../reminders/view/reminders_section.dart';

import '../../../../core/ui/app_spacing.dart';
import '../sections/about_section.dart';
import '../sections/appearance_section.dart';
import '../sections/mushaf_style_section.dart';
import '../sections/quran_font_section.dart';
import '../sections/reading_mode_section.dart';
import '../sections/translation_section.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.help_outline),
              title: const Text('كيف تستخدم التطبيق'),
              subtitle: const Text('شرح سريع بالصور'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.guide),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: ListTile(
              leading: const Icon(Icons.auto_awesome_outlined),
              title: const Text('الجديد في وارِف'),
              subtitle: const Text('ما أضافه كل إصدار'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.whatsNew),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const AppearanceSection(),
          const SizedBox(height: AppSpacing.md),
          const QuranFontSection(),
          const SizedBox(height: AppSpacing.md),
          const ReadingModeSection(),
          const SizedBox(height: AppSpacing.md),
          const MushafStyleSection(),
          const SizedBox(height: AppSpacing.md),
          const TranslationSection(),
          const SizedBox(height: AppSpacing.md),
          const RemindersSection(),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: ListTile(
              leading: const Icon(Icons.nights_stay_outlined),
              title: const Text('تنبيهات الصيام ورمضان'),
              subtitle: const Text('الاثنين والخميس، الأيام البيض، السحور، التراويح'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.seasonalAlerts),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: ListTile(
              leading: const Icon(Icons.notifications_active_outlined),
              title: const Text('الأذان والمواقيت'),
              subtitle: const Text('صوت الأذان، التنبيه قبله، طريقة الحساب'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.prayerSettings),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: ListTile(
              leading: const Icon(Icons.download_for_offline_outlined),
              title: const Text('تحميلات التلاوات'),
              subtitle: const Text('استمع دون إنترنت وتابع المساحة المستخدمة'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.downloads),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const AboutSection(),
        ],
      ),
    );
  }
}
