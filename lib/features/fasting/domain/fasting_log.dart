import 'package:equatable/equatable.dart';

/// What the user says about one day.
enum FastMark {
  fasted('صمت'),
  missed('فطرت، وعليّا قضاء'),
  qada('صمت قضاء');

  const FastMark(this.label);
  final String label;
}

/// Days the user marked, and how many are still to be made up. It only counts
/// what was entered: who owes a fast, and for what, is not the app's to say.
class FastingLog extends Equatable {
  const FastingLog({this.older = 0, this.marks = const {}});

  /// Days owed from before the log was started.
  final int older;

  /// By Gregorian day ("2027-02-10"), so a change of the moon offset never
  /// moves a mark to another day.
  final Map<String, FastMark> marks;

  static String keyOf(DateTime d) =>
      '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';

  FastMark? on(DateTime day) => marks[keyOf(day)];

  int _count(FastMark m) => marks.values.where((v) => v == m).length;

  /// Days still to be made up.
  int get owed {
    final n = older + _count(FastMark.missed) - _count(FastMark.qada);
    return n < 0 ? 0 : n;
  }

  /// Sets the mark of [day], or removes it when [mark] is null.
  FastingLog mark(DateTime day, FastMark? mark) {
    final next = {...marks}..remove(keyOf(day));
    if (mark != null) next[keyOf(day)] = mark;
    return FastingLog(older: older, marks: next);
  }

  FastingLog withOlder(int days) => FastingLog(older: days < 0 ? 0 : days, marks: marks);

  Map<String, Object> toJson() => {
        'older': older,
        'days': {for (final e in marks.entries) e.key: e.value.name},
      };

  static final _day = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  factory FastingLog.fromJson(Object? json) {
    if (json is! Map) return const FastingLog();
    final older = json['older'], days = json['days'];
    final names = FastMark.values.asNameMap();
    return FastingLog(
      older: older is int && older > 0 ? older : 0,
      marks: {
        if (days is Map)
          for (final MapEntry(:key, :value) in days.entries)
            if (key is String && _day.hasMatch(key)) key: ?names[value],
      },
    );
  }

  @override
  List<Object?> get props => [older, marks];
}
