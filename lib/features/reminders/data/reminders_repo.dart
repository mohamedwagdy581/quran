import '../../../core/storage/prefs_storage.dart';
import '../domain/reminder.dart';

class RemindersRepo {
  RemindersRepo(this._storage);

  final PrefsStorage _storage;
  static String _key(ReminderKind k) => 'reminders.${k.name}';

  Reminder get(ReminderKind k) {
    final j = _storage.getJson(_key(k));
    if (j is Map && j['h'] is int && j['m'] is int && j['on'] is bool) {
      return Reminder(kind: k, enabled: j['on'] as bool, hour: j['h'] as int, minute: j['m'] as int);
    }
    return Reminder(kind: k, enabled: false, hour: k.defaultHour, minute: k.defaultMinute);
  }

  List<Reminder> all() => [for (final k in ReminderKind.values) get(k)];

  Future<void> save(Reminder r) => _storage.setJson(_key(r.kind), {'on': r.enabled, 'h': r.hour, 'm': r.minute});
}
