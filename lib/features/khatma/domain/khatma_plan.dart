import 'package:equatable/equatable.dart';

import '../../hijri/domain/hijri_date_service.dart';

/// A plan to finish the 604-page Mushaf in [days] days, starting [start].
class KhatmaPlan extends Equatable {
  const KhatmaPlan({required this.days, required this.start, this.done = const {}, this.lastRead});

  static const totalPages = 604;
  static const choices = [15, 30, 60, 90];

  final int days;

  /// Local date (midnight) of day 1.
  final DateTime start;

  /// Day numbers (1-based) the user marked as read.
  final Set<int> done;

  /// Date of the last day the user marked a wird as read, whichever wird it was.
  final DateTime? lastRead;

  static DateTime dateOnly(DateTime t) => DateTime(t.year, t.month, t.day);

  /// Page range of the wird for [day].
  ({int from, int to}) pagesOf(int day) => (
        from: ((day - 1) * totalPages / days).floor() + 1,
        to: (day * totalPages / days).floor(),
      );

  /// Day number for [now] (may exceed [days] when the plan is overdue).
  int dayOf(DateTime now) => HijriDateService.daysBetween(start, now) + 1;

  double get progress => done.length / days;
  bool get finished => done.length >= days;

  /// First day not yet read.
  int get nextDay {
    for (var d = 1; d <= days; d++) {
      if (!done.contains(d)) return d;
    }
    return days;
  }

  /// Days behind schedule as of [now].
  int behind(DateTime now) {
    final due = dayOf(now).clamp(0, days);
    return [for (var d = 1; d <= due; d++) if (!done.contains(d)) d].length;
  }

  /// Consecutive days read, counting back from the last read day.
  int get streak {
    if (done.isEmpty) return 0;
    var d = done.reduce((a, b) => a > b ? a : b);
    var n = 0;
    while (done.contains(d)) {
      n++;
      d--;
    }
    return n;
  }

  /// The plan after [day] was ticked or unticked on the date of [now].
  KhatmaPlan toggled(int day, DateTime now) {
    final next = {...done};
    final today = dateOnly(now);
    final read = next.add(day);
    if (!read) next.remove(day);
    return KhatmaPlan(
      days: days,
      start: start,
      done: next,
      // Unticking on the same day takes back a mistake.
      lastRead: read ? today : (lastRead == today ? null : lastRead),
    );
  }

  Map<String, Object> toJson() => {
        'days': days,
        'start': start.millisecondsSinceEpoch,
        'done': done.toList()..sort(),
        'lastRead': ?lastRead?.millisecondsSinceEpoch,
      };

  static KhatmaPlan? fromJson(Object? json) {
    if (json is! Map) return null;
    final days = json['days'], start = json['start'], done = json['done'], lastRead = json['lastRead'];
    if (days is! int || start is! int || done is! List || days < 1) return null;
    return KhatmaPlan(
      days: days,
      start: dateOnly(DateTime.fromMillisecondsSinceEpoch(start)),
      done: done.whereType<int>().toSet(),
      lastRead: lastRead is int ? dateOnly(DateTime.fromMillisecondsSinceEpoch(lastRead)) : null,
    );
  }

  @override
  List<Object?> get props => [days, start, done, lastRead];
}
