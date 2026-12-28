"""Builds assets/data/mushaf_lines.json: how each page of the Madinah mushaf
is divided into its 15 lines (8 on pages 1 and 2).

    python3 tool/mushaf_lines/build_lines.py words.json

One list per page, one number per line from top to bottom:
   n > 0  that many words of the page's text (an ayah's number is a word)
   0      the basmala before a surah
   -s     the title of surah s

`words.json` comes from fetch_lines.py. The Quran text itself is only read,
to count its words; it is never changed.
"""
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
DATA = ROOT / "assets" / "data"

# The two sources join these words differently: (first word, words it covers
# in the other source, words it covers in ours).
JOINS = {
    "2:181": (2, 1, 2), "8:6": (3, 1, 2), "13:37": (7, 1, 2), "37:130": (2, 1, 2),
    "12:11": (2, 2, 1), "15:7": (0, 2, 1), "41:47": (24, 2, 1), "41:51": (5, 2, 1),
}


def lines_of(key, words, count):
    """The line of each of our [count] words in one ayah."""
    lines = [w[4] for w in words]
    if len(lines) == count:
        return lines
    at, theirs, ours = JOINS[key]
    joined = lines[at:at + theirs]
    assert len(set(joined)) == 1, f"{key}: joined words are on two lines"
    out = lines[:at] + [joined[0]] * ours + lines[at + theirs:]
    assert len(out) == count, f"{key}: {len(out)} words, expected {count}"
    return out


def build(words, ayahs):
    pages = [{} for _ in range(604)]
    firsts = []
    for a in ayahs:
        key = f"{a['sura_no']}:{a['aya_no']}"
        assert {w[3] for w in words[key]} == {a["page"]}, f"{key}: other page"
        lines = lines_of(key, words[key], len(a["aya_text"].split()))
        assert lines == sorted(lines), key
        page = pages[a["page"] - 1]
        for n in lines:
            page[n] = page.get(n, 0) + 1
        if a["aya_no"] == 1:
            firsts.append((a["sura_no"], a["page"], lines[0]))
    for surah, page, line in firsts:
        above = [-surah] if surah in (1, 9) else [0, -surah]
        for value in above:
            line -= 1
            if line == 0:  # the title closes the page before
                page, line = page - 1, 15
            assert line not in pages[page - 1], f"surah {surah}: line taken"
            pages[page - 1][line] = value
    for i, page in enumerate(pages):
        want = 8 if i < 2 else 15
        assert sorted(page) == list(range(1, want + 1)), f"page {i + 1}: {sorted(page)}"
    return [[page[n] for n in sorted(page)] for page in pages]


if __name__ == "__main__":
    ayahs = json.loads((DATA / "quran_hafs.json").read_text())
    result = build(json.load(open(sys.argv[1])), ayahs)
    (DATA / "mushaf_lines.json").write_text(json.dumps(result, separators=(",", ":")) + "\n")
    print("pages:", len(result), "lines:", sum(map(len, result)))
