import 'dart:io';

import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:path_provider/path_provider.dart';

import '../../features/whats_new/introduction.dart';
import '../../features/fasting/data/fasting_repo.dart';
import '../../features/hifz/data/hifz_repo.dart';
import '../../features/home_widgets/data/home_widget_sync.dart';
import '../../features/khatma/data/khatma_repo.dart';
import '../../features/khatma/domain/wird_nudges.dart';
import '../../features/prayer/data/repos/prayer_repo_impl.dart';
import '../../features/prayer/data/services/adhan_notification_scheduler.dart';
import '../../features/prayer/data/services/device_adhan_sound_picker.dart';
import '../../features/prayer/data/services/device_muezzin_sounds.dart';
import '../../features/prayer/domain/adhan_sound_picker.dart';
import '../../features/prayer/domain/muezzin_sounds.dart';
import '../../features/prayer/domain/prayer_alerts.dart';
import '../../features/prayer/data/services/gps_location_service.dart';
import '../../features/prayer/domain/repos/prayer_repo.dart';
import '../../features/quran/data/datasources/quran_local_source.dart';
import '../../features/quran/data/repos/quran_repo_impl.dart';
import '../../features/quran/data/repos/reading_progress_repo_impl.dart';
import '../../features/quran/domain/repos/quran_repo.dart';
import '../../features/quran/domain/repos/reading_progress_repo.dart';
import '../../features/recitation/data/player/just_audio_ayah_player.dart';
import '../../features/recitation/data/repos/recitation_repo_impl.dart';
import '../../features/recitation/domain/repos/recitation_repo.dart';
import '../../features/recitation/view/cubit/recitation_cubit.dart';
import '../../features/reminders/data/local_reminder_scheduler.dart';
import '../../features/reminders/data/reminders_repo.dart';
import '../../features/reminders/domain/reminder.dart';
import '../../features/seasonal/data/seasonal_notification_scheduler.dart';
import '../../features/seasonal/data/seasonal_repo.dart';
import '../../features/seasonal/domain/seasonal_alerts.dart';
import '../../features/tafsir/data/tafsir_repo_impl.dart';
import '../../features/tafsir/domain/tafsir_repo.dart';
import '../../features/translation/data/translation_repo_impl.dart';
import '../../features/translation/domain/translation_repo.dart';
import '../notifications/local_notifications.dart';
import '../routing/app_router.dart';
import '../settings/app_settings_cubit.dart';
import '../storage/prefs_storage.dart';

/// Composition root: creates the app's long-lived services once.
///
/// Pages get their repos from here (`AppDI.xRepo`) and pass them to their
/// cubits, so cubits never construct dependencies themselves.
abstract final class AppDI {
  static late final PrefsStorage storage;
  static late final Introduction introduction;
  static late final AppSettingsCubit settingsCubit;
  static late final QuranRepo quranRepo;
  static late final ReadingProgressRepo readingRepo;
  static late final RecitationRepo recitationRepo;

  /// App-wide player, so recitation continues across screens.
  static late final RecitationCubit recitationCubit;
  static late final TafsirRepo tafsirRepo;
  static late final TranslationRepo translationRepo;
  static late final KhatmaRepo khatmaRepo;
  static late final FastingRepo fastingRepo;
  static late final HifzRepo hifzRepo;
  static late final RemindersRepo remindersRepo;
  static late final ReminderScheduler reminderScheduler;
  static late final SeasonalRepo seasonalRepo;
  static late final PrayerRepo prayerRepo;
  static late final LocationService locationService;
  static late final LocalNotifications notifications;
  static late final AdhanNotificationScheduler adhanScheduler;
  static const AdhanSoundPicker adhanSounds = DeviceAdhanSoundPicker();
  static final MuezzinSounds muezzinSounds = DeviceMuezzinSounds(tempDir: getTemporaryDirectory);

  /// Reschedules adhan and seasonal alerts; call after either's settings change.
  static late final PrayerAlerts prayerAlerts;

  /// Evening alerts for an unread wird; refresh after the khatma changes.
  static late final WirdNudges wirdNudges;

  /// Home-screen widgets (next prayer, wird, ayah of the day).
  static late final HomeWidgetSync homeWidgets;

  /// Device IANA time zone, e.g. `Africa/Cairo` ('UTC' if unknown).
  static late final String timeZone;

  static Future<void> init() async {
    storage = await PrefsStorage.create();
    introduction = Introduction(storage);
    timeZone = await _deviceTimeZone();
    settingsCubit = AppSettingsCubit(storage);
    quranRepo = QuranRepoImpl(QuranLocalSource());
    readingRepo = ReadingProgressRepoImpl(storage);
    recitationRepo = RecitationRepoImpl(storage, rootDir: getApplicationDocumentsDirectory);
    recitationCubit = RecitationCubit(recitationRepo, quranRepo, JustAudioAyahPlayer());
    tafsirRepo = TafsirRepoImpl(rootDir: getApplicationSupportDirectory);
    translationRepo = TranslationRepoImpl(rootDir: getApplicationSupportDirectory);
    khatmaRepo = KhatmaRepo(storage);
    fastingRepo = FastingRepo(storage);
    hifzRepo = HifzRepo(storage);
    remindersRepo = RemindersRepo(storage);
    // Tapping a notification opens its screen (khatma, azkar, prayer).
    notifications = LocalNotifications(onOpen: appRouter.go);
    reminderScheduler = LocalReminderScheduler(notifications);
    prayerRepo = PrayerRepoImpl(storage, timeZone: () => timeZone);
    locationService = GpsLocationService();
    adhanScheduler = AdhanNotificationScheduler(notifications, adhanSounds);
    seasonalRepo = SeasonalRepo(storage);
    wirdNudges = WirdNudges(khatmaRepo, SeasonalNotificationScheduler.wird(notifications));
    prayerAlerts = PrayerAlerts(
      prayerRepo,
      adhanScheduler,
      seasonal: SeasonalAlerts(
        seasonalRepo,
        prayerRepo,
        SeasonalNotificationScheduler(notifications),
        isIOS: Platform.isIOS,
      ),
      reserved: () => wirdNudges.reserved,
    );
    homeWidgets = HomeWidgetSync(prayerRepo, khatmaRepo, quranRepo);
    // Start parsing the Mushaf now so the first screen finds it ready.
    quranRepo.getSurahs().ignore();
  }

  static Future<String> _deviceTimeZone() async {
    try {
      return (await FlutterTimezone.getLocalTimezone()).identifier;
    } catch (_) {
      return 'UTC';
    }
  }
}
