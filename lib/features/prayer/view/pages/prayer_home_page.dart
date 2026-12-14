import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/coming_soon.dart';
import '../../../../core/widgets/settings_action.dart';

class PrayerHomePage extends StatelessWidget {
  const PrayerHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الصلاة'), actions: const [SettingsAction()]),
      body: const ComingSoon(icon: Icons.mosque, message: 'مواقيت الصلاة والقبلة (الخطة ٧)'),
    );
  }
}
