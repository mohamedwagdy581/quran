/// The five prayers plus sunrise (shown in the list, never an adhan).
enum Prayer {
  fajr('الفجر'),
  sunrise('الشروق'),
  dhuhr('الظهر'),
  asr('العصر'),
  maghrib('المغرب'),
  isha('العشاء');

  const Prayer(this.label);
  final String label;

  bool get hasAdhan => this != sunrise;

  /// Friday noon prayer label.
  String labelOn(DateTime day) => this == dhuhr && day.weekday == DateTime.friday ? 'الجمعة' : label;
}

/// Prayer times of one day, in local time.
class DayTimes {
  const DayTimes(this.date, this.times);

  final DateTime date;
  final Map<Prayer, DateTime> times;

  DateTime operator [](Prayer p) => times[p]!;
}
