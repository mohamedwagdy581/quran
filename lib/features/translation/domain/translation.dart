import 'dart:ui' show TextDirection;

/// Translations of the meanings published by QuranEnc.com. Allowed while the
/// app is free and ad-free; `tool/check_quranenc.sh` checks the versions
/// before every release.
enum Translation {
  english('english_rwwad', 'English', 'English Translation - Rowwad Translation Center', '1.0.22'),
  french('french_rashid', 'Français', 'French Translation - Rachid Maach', '1.0.6'),
  urdu('urdu_junagarhi', 'اردو', 'Urdu Translation - Muhammad Junagarhi', '1.1.3', TextDirection.rtl),
  indonesian('indonesian_affairs', 'Indonesia', 'Indonesian Translation - Ministry of Religious Affairs', '1.0.1'),
  turkish('turkish_rwwad', 'Türkçe', 'Turkish Translation - Rowwad Translation Center', '1.0.4');

  const Translation(this.key, this.language, this.title, this.version, [this.direction = TextDirection.ltr]);

  /// Name in the QuranEnc API.
  final String key;

  /// Language name, written in that language.
  final String language;
  final String title;
  final String version;
  final TextDirection direction;

  /// Must show wherever the translation does.
  String get credit => 'Source: QuranEnc.com — $title (version $version)';
}

/// Translation of one ayah, exactly as published.
class AyahTranslation {
  const AyahTranslation(this.text, this.footnotes);

  /// May hold markers such as `[1]` that point at [footnotes].
  final String text;

  /// Empty when the ayah has none.
  final String footnotes;
}
