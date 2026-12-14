import 'package:just_audio_background/just_audio_background.dart';
import 'package:material_ui/material_ui.dart';

import 'app/my_app.dart';
import 'core/di/app_di.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Lock-screen / notification controls for recitations.
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.mohamedwagdy4153.quran.audio',
    androidNotificationChannelName: 'تلاوة القرآن',
    androidNotificationOngoing: true,
  );
  await AppDI.init();
  runApp(const MyApp());
}
