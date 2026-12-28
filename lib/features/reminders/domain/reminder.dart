import 'package:equatable/equatable.dart';

/// Daily reminders the app can schedule. [id] is the notification id.
enum ReminderKind {
  wird(1, 'ورد القرآن', 'متنساش وردك النهارده 📖', '/quran/khatma', 21, 0),
  morning(2, 'أذكار الصباح', 'أذكار الصباح ☀️ دقيقتين يحفظوك طول اليوم', '/azkar/category/morning', 6, 30),
  evening(3, 'أذكار المساء', 'أذكار المساء 🌙', '/azkar/category/evening', 17, 0),

  /// Id 4 (and 40, 41) was the Monday/Thursday fast, now in the seasonal feature.
  kahf(5, 'سورة الكهف', 'جمعة مباركة 🌿 متنساش سورة الكهف', '/quran/read/18', 10, 0, weekdays: [DateTime.friday]);

  const ReminderKind(this.id, this.title, this.body, this.route, this.defaultHour, this.defaultMinute,
      {this.weekdays = const []});
  final int id;
  final String title, body, route;
  final int defaultHour, defaultMinute;

  /// Empty = every day; otherwise only on these weekdays ([DateTime.monday]..).
  final List<int> weekdays;

  /// "كل يوم" / "كل جمعة".
  String get days => weekdays.isEmpty ? 'كل يوم' : 'كل جمعة';

  /// Notification ids used by this reminder (one per weekday when weekly).
  List<int> get ids => weekdays.isEmpty ? [id] : [for (var i = 0; i < weekdays.length; i++) id * 10 + i];
}

class Reminder extends Equatable {
  const Reminder({required this.kind, required this.enabled, required this.hour, required this.minute});

  final ReminderKind kind;
  final bool enabled;
  final int hour, minute;

  Reminder copyWith({bool? enabled, int? hour, int? minute}) =>
      Reminder(kind: kind, enabled: enabled ?? this.enabled, hour: hour ?? this.hour, minute: minute ?? this.minute);

  @override
  List<Object?> get props => [kind, enabled, hour, minute];
}

/// Schedules daily local notifications.
abstract interface class ReminderScheduler {
  /// Asks the OS for permission; true when notifications are allowed.
  Future<bool> requestPermission();
  Future<void> scheduleDaily(Reminder r);
  Future<void> cancel(ReminderKind kind);
}

/// Puts the enabled reminders back into the OS. Called on every launch, so
/// ones scheduled by an older version pick up changes such as the group.
Future<void> rescheduleReminders(Iterable<Reminder> reminders, ReminderScheduler scheduler) async {
  for (final r in reminders.where((r) => r.enabled)) {
    await scheduler.scheduleDaily(r);
  }
}
