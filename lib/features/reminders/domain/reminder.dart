import 'package:equatable/equatable.dart';

/// Daily reminders the app can schedule. [id] is the notification id.
enum ReminderKind {
  wird(1, 'ورد القرآن', 'متنساش وردك النهارده 📖', '/quran/khatma', 21, 0),
  morning(2, 'أذكار الصباح', 'أذكار الصباح ☀️ دقيقتين يحفظوك طول اليوم', '/azkar/category/morning', 6, 30),
  evening(3, 'أذكار المساء', 'أذكار المساء 🌙', '/azkar/category/evening', 17, 0);

  const ReminderKind(this.id, this.title, this.body, this.route, this.defaultHour, this.defaultMinute);
  final int id;
  final String title, body, route;
  final int defaultHour, defaultMinute;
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
