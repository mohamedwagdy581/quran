import 'package:path_provider/path_provider.dart';

import '../../features/khatma/data/khatma_repo.dart';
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
import '../../features/tafsir/data/tafsir_repo_impl.dart';
import '../../features/tafsir/domain/tafsir_repo.dart';
import '../routing/app_router.dart';
import '../settings/app_settings_cubit.dart';
import '../storage/prefs_storage.dart';

/// Composition root: creates the app's long-lived services once.
///
/// Pages get their repos from here (`AppDI.xRepo`) and pass them to their
/// cubits, so cubits never construct dependencies themselves.
abstract final class AppDI {
  static late final PrefsStorage storage;
  static late final AppSettingsCubit settingsCubit;
  static late final QuranRepo quranRepo;
  static late final ReadingProgressRepo readingRepo;
  static late final RecitationRepo recitationRepo;

  /// App-wide player, so recitation continues across screens.
  static late final RecitationCubit recitationCubit;
  static late final TafsirRepo tafsirRepo;
  static late final KhatmaRepo khatmaRepo;
  static late final RemindersRepo remindersRepo;
  static late final ReminderScheduler reminderScheduler;

  static Future<void> init() async {
    storage = await PrefsStorage.create();
    settingsCubit = AppSettingsCubit(storage);
    quranRepo = QuranRepoImpl(QuranLocalSource());
    readingRepo = ReadingProgressRepoImpl(storage);
    recitationRepo = RecitationRepoImpl(storage, rootDir: getApplicationDocumentsDirectory);
    recitationCubit = RecitationCubit(recitationRepo, quranRepo, JustAudioAyahPlayer());
    tafsirRepo = TafsirRepoImpl(rootDir: getApplicationSupportDirectory);
    khatmaRepo = KhatmaRepo(storage);
    remindersRepo = RemindersRepo(storage);
    // Tapping a reminder opens its screen (khatma, morning/evening azkar).
    reminderScheduler = LocalReminderScheduler(onOpen: appRouter.push);
    // Start parsing the Mushaf now so the first screen finds it ready.
    quranRepo.getSurahs().ignore();
  }
}
