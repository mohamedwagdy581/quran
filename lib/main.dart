import 'package:home_widget/home_widget.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:material_ui/material_ui.dart';

import 'app/my_app.dart';
import 'core/di/app_di.dart';
import 'core/routing/app_router.dart';
import 'core/routing/app_routes.dart';
import 'features/home_widgets/data/home_widget_sync.dart';
import 'features/reminders/domain/reminder.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Lock-screen / notification controls for recitations.
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.mohamedwagdy4153.quran.audio',
    androidNotificationChannelName: 'تلاوة القرآن',
    androidNotificationIcon: 'drawable/ic_stat_warif',
    androidNotificationOngoing: true,
  );
  await AppDI.init();
  runApp(const MyApp());
  // Prayer alerts are planned ~10 days ahead: top them up on every launch.
  AppDI.prayerAlerts.refresh().ignore();
  AppDI.wirdNudges.refresh().ignore();
  rescheduleReminders(AppDI.remindersRepo.all(), AppDI.reminderScheduler).ignore();
  _homeWidgets();
}

/// Opens the guide or the additions, unless the user came for something else.
Future<void> _introduce() async {
  await WidgetsBinding.instance.endOfFrame;
  if (appRouter.state.uri.path != AppRoutes.quran) return;
  final page = await AppDI.introduction.next();
  if (page != null) appRouter.push(page).ignore();
}

/// Keeps the home-screen widgets fresh and opens the screen a widget points at.
void _homeWidgets() {
  AppDI.homeWidgets.refresh().ignore();
  // Whatever changed in the app reaches the widgets when the user leaves it.
  // The binding keeps the listener for the life of the app.
  AppLifecycleListener(
    onHide: () => AppDI.homeWidgets.refresh().ignore(),
    onResume: () {
      AppDI.homeWidgets.refresh().ignore();
      AppDI.prayerAlerts.refreshIfNewDay().ignore();
      AppDI.wirdNudges.refresh().ignore();
    },
  );
  void open(Uri? uri) {
    final route = HomeWidgetSync.routeOf(uri);
    if (route != null) appRouter.go(route);
  }

  HomeWidget.initiallyLaunchedFromHomeWidget().then(open, onError: (_) {}).whenComplete(_introduce);
  HomeWidget.widgetClicked.listen(open, onError: (_) {});
}
