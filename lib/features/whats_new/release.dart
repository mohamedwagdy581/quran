import 'package:material_ui/material_ui.dart';

import '../../core/routing/app_routes.dart';

/// Something a release added, and where to try it.
class Novelty {
  const Novelty(this.icon, this.title, this.text, {this.route});

  final IconData icon;
  final String title, text;
  final String? route;
}

/// What a version brought. Every version gets one before it is published;
/// a test compares the newest with the version in pubspec.yaml.
class Release {
  const Release(this.version, this.items);

  final String version;
  final List<Novelty> items;

  static Release get latest => all.first;

  /// Newest first.
  static final all = [
    Release('1.0.6', [
      Novelty(
        Icons.visibility_off_outlined,
        'اختبر حفظك',
        'تُخفى كلمات الآيات وتظهر كلمةً كلمة أو آيةً آية، وتُحفظ الآيات التي أخطأت فيها للمراجعة. '
            'في صفحات المصحف اضغط «⋮» ثم «اختبر حفظك».',
        route: AppRoutes.readPage(604),
      ),
      const Novelty(
        Icons.event_available_outlined,
        'الصيام والقضاء',
        'سجّل أيام صيامك على التقويم الهجري، واعرف ما بقي عليك من قضاء.',
        route: AppRoutes.fasting,
      ),
      const Novelty(
        Icons.notifications_active_outlined,
        'تنبيه الورد',
        'تنبيه في الوقت الذي تختاره، يصلك فقط إن لم تُكمل ورد الختمة.',
        route: AppRoutes.khatma,
      ),
      const Novelty(
        Icons.filter_list,
        'بحث أدق',
        'كل النتائج دون حد أقصى، مع عددها في كل سورة أو جزء.',
        route: AppRoutes.quranSearch,
      ),
      const Novelty(
        Icons.translate,
        'العربية الفصحى',
        'أعدنا كتابة نصوص التطبيق بالعربية الفصحى لتناسب الجميع.',
      ),
    ]),
  ];
}
