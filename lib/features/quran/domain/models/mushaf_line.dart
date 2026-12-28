import 'ayah.dart';

/// The words of one ayah that share a line: `ayah.text` from [start] up to
/// (not including) [end].
typedef AyahPart = ({Ayah ayah, int start, int end});

/// One line of a page of the printed Madinah mushaf.
sealed class MushafLine {
  const MushafLine();

  static final _word = RegExp('[^ ]+');

  /// Lays the words of a page's [ayahs] out as the print does. [counts] is one
  /// page of `assets/data/mushaf_lines.json`: words in a line, 0 for the
  /// basmala, or minus a surah's number for its title.
  static List<MushafLine> layOut(List<Ayah> ayahs, List<int> counts) {
    final words = [
      for (final a in ayahs)
        for (final m in _word.allMatches(a.text)) (ayah: a, start: m.start, end: m.end),
    ];
    final lines = <MushafLine>[];
    var at = 0;
    for (final n in counts) {
      if (n < 0) {
        lines.add(MushafTitle(-n));
      } else if (n == 0) {
        lines.add(const MushafBasmala());
      } else {
        final parts = <AyahPart>[];
        for (final w in words.skip(at).take(n)) {
          if (parts.isNotEmpty && parts.last.ayah == w.ayah) {
            parts.last = (ayah: w.ayah, start: parts.last.start, end: w.end);
          } else {
            parts.add(w);
          }
        }
        lines.add(MushafText(parts, words: n));
        at += n;
      }
    }
    assert(at == words.length, 'lines hold $at of ${words.length} words');
    return lines;
  }
}

class MushafTitle extends MushafLine {
  const MushafTitle(this.surahNumber);

  /// May be the next page's surah: some titles close the page before it.
  final int surahNumber;
}

class MushafBasmala extends MushafLine {
  const MushafBasmala();
}

class MushafText extends MushafLine {
  const MushafText(this.parts, {required this.words});

  final List<AyahPart> parts;
  final int words;
}
