/// Lists of azkar categories that open in the counter reader.
enum AzkarCollection {
  /// The bundled categories (morning, evening, sleep...).
  muslim('list', 'أذكار المسلم'),

  /// Hisn al-Muslim chapters not covered by [muslim].
  situational('situational', 'أذكار المواقف'),

  /// Curated Hisn al-Muslim supplications.
  prophetic('prophetic', 'أدعية نبوية'),

  /// Hisn al-Muslim chapters said inside the prayer, plus istikhara and witr.
  prayer('prayer', 'أذكار الصلاة');

  const AzkarCollection(this.key, this.title);

  final String key;
  final String title;

  static AzkarCollection? fromKey(String key) =>
      values.where((c) => c.key == key).firstOrNull;
}
