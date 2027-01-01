"""Builds assets/data/tajweed.json from cpfair/quran-tajweed (CC BY 4.0).

The rules are offsets into Tanzil's Uthmani text, but the app's Mushaf is
encoded as glyphs of the HafsSmart font. This learns which letters each glyph
draws (from all words, by expectation maximisation), then moves every rule onto
the glyphs that draw its letters. The Mushaf text itself is never changed.

    python3 -I tool/tajweed/build_tajweed.py tajweed.json quran-uthmani.txt [report.json]

Inputs: output/tajweed.hafs.uthmani-pause-sajdah.json from the repository, and
the quran-uthmani.txt its README links (not a newer Tanzil file).
"""
import collections as C
import json
import math
import os
import sys
import unicodedata as U

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
QURAN = os.path.join(ROOT, 'assets/data/quran_hafs.json')
OUT = os.path.join(ROOT, 'assets/data/tajweed.json')
RLM = '\u200f'

# Index = the number stored in the asset, same order as TajweedRule in Dart.
CLASSES = ['ghunnah', 'qalqalah', 'madd2', 'madd246', 'madd45', 'madd6', 'silent']
CLASS_OF = {
    'ghunnah': 0, 'ikhfa': 0, 'ikhfa_shafawi': 0, 'idghaam_ghunnah': 0, 'idghaam_shafawi': 0, 'iqlab': 0,
    'qalqalah': 1, 'madd_2': 2, 'madd_246': 3, 'madd_munfasil': 4, 'madd_muttasil': 4, 'madd_6': 5,
    'silent': 6, 'hamzat_wasl': 6, 'lam_shamsiyyah': 6, 'idghaam_no_ghunnah': 6,
    'idghaam_mutajanisayn': 6, 'idghaam_mutaqaribayn': 6,
}
# When one glyph draws letters of several rules.
PRIORITY = [5, 4, 3, 1, 0, 2, 6]
SIZE_COST = {0: 4, 1: 0, 2: 2.5, 3: 4, 4: 5, 5: 6}  # By letters drawn; 5 is the most without a pin.

SILENT = CLASSES.index('silent')
# Rules the source marks over two letters though only the first changes: the
# noon, tanween or meem. The letter after it is sounded as usual.
FIRST_ONLY = {'ikhfa', 'iqlab', 'ikhfa_shafawi', 'idghaam_no_ghunnah'}
TANWEEN = '\u064b\u064c\u064d'

# Ayahs where the two texts divide words differently: two words written
# together in the app (index of the first), and one word the app writes as two.
JOINED_IN_APP = {(12, 11): 2, (15, 7): 0, (41, 47): 24, (41, 51): 5}
SPLIT_IN_APP = {(2, 181), (8, 6), (13, 37)}
BADAMA = '\u0628\u064e\u0639\u0652\u062f\u064e\u0645\u064e\u0627'


# How many letters a glyph draws, read off the font by eye, for the ones that
# counting alone gets wrong: pause marks draw none, a lam-alef draws both.
LETTERS_DRAWN = {
    **{g: 0 for g in [*range(0xE000, 0xE01D), 0xEA78, 0xEA79, 0xE950]},
    **{g: 1 for g in [*range(0xEA80, 0xEA9B), 0xE3FB, 0xE3FC, 0xE3FD, 0xE330, 0xE8FF,
                       0xE171, 0xE1EA, 0xE1EF, 0xE1F0, 0xE31B, 0xE463, 0xE1FF]},
    **{g: 2 for g in [*range(0xE49C, 0xE4AA), 0xE4B5, 0xE497, 0xE79C, 0xE83F, 0xE84B, 0xE839, 0xE7F8,
                       0xE7BC, 0xE7F0, 0xE7FD, 0xE82F, 0xE522, 0xE627, 0xE4CE, *range(0xE7DD, 0xE7F0),
                       *range(0xE7F1, 0xE7FA), *range(0xE80B, 0xE82C), *range(0xE839, 0xE83F)]},
    0xE8EC: 3, 0xE491: 3, 0xE48F: 3, 0xE5FD: 3, 0xE5FE: 3, 0xE611: 3,
    0xE8DC: 6, 0xE8E0: 7, 0xE8E4: 6, 0xE8E6: 6, 0xE905: 6,
}
# Words drawn as one glyph (those with the sajdah line above). One colour would
# cover the whole word, so they stay plain.
WHOLE_WORD = {*map(chr, range(0xE8DC, 0xE8EB)), chr(0xE905)}


def letters(word, offset):
    """(letter with its marks, start, end) — a dagger alif counts as a letter."""
    out = []
    for i, c in enumerate(word):
        if out and U.category(c) == 'Mn' and c != '\u0670':
            out[-1] = (out[-1][0] + c, out[-1][1], offset + i + 1)
        else:
            out.append((c, offset + i, offset + i + 1))
    return out


def is_mark(word):
    return all(U.category(c) in ('Mn', 'So', 'Lm') for c in word)


def glyph_words(text):
    """Words of the app's text as lists of (glyph, index in the text)."""
    words, cur = [], []
    for i, c in enumerate(text):
        if c == ' ':
            if cur:
                words.append(cur)
            cur = []
        elif c != RLM:
            cur.append((c, i))
    return words + [cur] if cur else words


def tanzil_words(text):
    words, i = [], 0
    for w in text.split(' '):
        if w and not is_mark(w):
            words.append(letters(w, i))
        i += len(w) + 1
    return words


def misleading(rule, text):
    """Silent marks that would grey a sounded letter: the saad read as seen
    (2:245, 7:69), and a tanween, which sits on a letter that is sounded."""
    start = text[rule['start']]
    return rule['rule'] == 'silent' and start == 'ص' or rule['rule'] == 'idghaam_no_ghunnah' and start in TANWEEN


def own_letters(rule, text):
    """The rule, ending before the next letter when that one is not part of it."""
    if rule['rule'] not in FIRST_ONLY:
        return rule
    end = rule['end'] - 1
    while U.category(text[end]) == 'Mn' and text[end] != '\u0670':
        end -= 1
    while text[end - 1] == ' ':
        end -= 1
    assert end > rule['start'], (rule, text)
    return {**rule, 'end': end}


def align(glyphs, segs, prob, strict):
    best = {(0, 0): (0.0, None)}
    n, m = len(glyphs), len(segs)
    for i in range(n):
        seen = prob.get(glyphs[i])
        total = sum(seen.values()) if seen else 0
        top = seen.most_common(1)[0] if seen else None
        drawn = LETTERS_DRAWN.get(ord(glyphs[i]))
        for j in range(m + 1):
            if (i, j) not in best:
                continue
            for size, cost in SIZE_COST.items() if drawn is None else [(drawn, 0)]:
                if j + size > m:
                    break
                seg = segs[j:j + size]
                # Once a glyph's letters are clear, it always draws the same ones.
                if strict and top and top[1] >= 3 and top[1] / total > .5 and seg != top[0]:
                    continue
                p = math.log((seen[seg] + 1e-4) / (total + 1)) if seen else 0
                v = best[i, j][0] + p - cost
                if (i + 1, j + size) not in best or v > best[i + 1, j + size][0]:
                    best[i + 1, j + size] = (v, (i, j))
    if (n, m) not in best:
        return None
    path, at = [], (n, m)
    while best[at][1]:
        prev = best[at][1]
        path.append((prev[1], at[1]))
        at = prev
    return path[::-1]


def learn(uniq):
    prob = {}
    for glyphs, segs in uniq:
        if len(glyphs) == len(segs) and not any(ord(g) in LETTERS_DRAWN for g in glyphs):
            for g, s in zip(glyphs, segs):
                prob.setdefault(g, C.Counter())[(s,)] += 1
    for step in range(9):
        new = {}
        for glyphs, segs in uniq:
            # The first rounds are free; then each glyph settles on its letters.
            path = (align(glyphs, segs, prob, True) if step > 5 else None) or align(glyphs, segs, prob, False)
            for g, (a, b) in zip(glyphs, path or ()):
                new.setdefault(g, C.Counter())[segs[a:b]] += 1
        prob = new
    return prob


def main():
    rules_file, text_file = sys.argv[1:3]
    ayahs = json.load(open(QURAN, encoding='utf-8'))
    rules = {(x['surah'], x['ayah']): x['annotations'] for x in json.load(open(rules_file))}
    tanzil = {}
    for line in open(text_file, encoding='utf-8'):
        p = line.rstrip('\n').split('|', 2)
        if len(p) == 3:
            tanzil[int(p[0]), int(p[1])] = p[2]

    rules = {k: [own_letters(r, tanzil[k]) for r in v if not misleading(r, tanzil[k])]
             for k, v in rules.items()}

    words, uniq = {}, C.Counter()
    for x in ayahs:
        key = (x['sura_no'], x['aya_no'])
        ours, theirs = glyph_words(x['aya_text'].strip()), tanzil_words(tanzil[key])
        if key[1] == 1 and key[0] not in (1, 9):
            theirs = theirs[4:]  # Tanzil keeps the basmala in the first ayah.
        ours.pop()  # The ayah-end mark.
        if key in JOINED_IN_APP:
            k = JOINED_IN_APP[key]
            theirs[k:k + 2] = [theirs[k] + theirs[k + 1]]
        elif key in SPLIT_IN_APP:
            k = [''.join(s for s, _, _ in w) for w in theirs].index(BADAMA)
            ours[k:k + 2] = [ours[k] + ours[k + 1]]
        if len(ours) != len(theirs):
            sys.exit(f'{key}: {len(ours)} words against {len(theirs)}')
        words[key] = list(zip(ours, theirs))
        for o, t in words[key]:
            uniq[tuple(g for g, _ in o), tuple(s for s, _, _ in t)] += 1

    prob = learn(uniq)
    path_of, loose = {}, []
    for glyphs, segs in uniq:
        path_of[glyphs, segs] = align(glyphs, segs, prob, True)
        if path_of[glyphs, segs] is None:
            loose.append((''.join(segs), len(glyphs)))
            path_of[glyphs, segs] = align(glyphs, segs, prob, False)

    out, lost, placed, pairs = [], [], C.Counter(), C.Counter()
    for x in ayahs:
        key = (x['sura_no'], x['aya_no'])
        text = x['aya_text'].strip()
        cls = [None] * len(text)
        hit = set()
        for ours, theirs in words[key]:
            path = path_of[tuple(g for g, _ in ours), tuple(s for s, _, _ in theirs)]
            for (g, i), (a, b) in zip(ours, path or ()):
                if a == b:
                    continue
                s, e = theirs[a][1], theirs[b - 1][2]
                found = [n for n, r in enumerate(rules[key]) if r['start'] < e and r['end'] > s]
                if g in WHOLE_WORD:
                    continue
                hit.update(found)
                # Grey says "not sounded": only when that is so for every letter drawn.
                mute = [n for n in found if CLASS_OF[rules[key][n]['rule']] == SILENT]
                if not all(any(rules[key][n]['start'] <= q and rules[key][n]['end'] > q for n in mute)
                           for _, q, _ in theirs[a:b]):
                    found = [n for n in found if n not in mute]
                if found:
                    cls[i] = min((CLASS_OF[rules[key][n]['rule']] for n in found), key=PRIORITY.index)
                    for n in found:
                        pairs[rules[key][n]['rule'], ''.join(q[0] for q in theirs[a:b])] += 1
        for n, r in enumerate(rules[key]):
            if key[1] == 1 and key[0] not in (1, 9) and theirs_start(words[key]) > r['start']:
                continue  # Rules of the basmala, which our ayah text does not hold.
            placed[r['rule']] += n in hit
            if n not in hit:
                lost.append((key, r))
        # Runs of one colour: start, length, class. A run may cross the marks
        # between glyphs, never a space.
        runs, i = [], 0
        while i < len(text):
            if cls[i] is None:
                i += 1
                continue
            j = end = i
            while j < len(text) and (text[j] == RLM or cls[j] == cls[i]):
                if text[j] != RLM:
                    end = j
                j += 1
            runs += [i, end - i + 1, cls[i]]
            i = end + 1
        out.append(runs)

    with open(OUT, 'w') as f:
        f.write('[\n' + ',\n'.join(json.dumps(r, separators=(',', ':')) for r in out) + '\n]\n')
    unsure = [g for g, c in prob.items() if c.most_common(1)[0][1] / sum(c.values()) < .97]
    print('ayahs', len(out), 'rules placed', sum(placed.values()), 'lost', len(lost), lost[:10])
    print('glyphs', len(prob), 'unsure', len(unsure), 'words without a strict match', len(loose), loose[:20])
    if len(sys.argv) > 3:
        json.dump({
            'glyphs': {f'{ord(g):x}': [[''.join(s), n] for s, n in c.most_common(4)] for g, c in prob.items()},
            'loose': [[''.join(s), [f'{ord(g):x}' for g in gs]] for gs, s in uniq if align(gs, s, prob, True) is None],
            'pairs': [[r, s, n] for (r, s), n in pairs.most_common()],
        }, open(sys.argv[3], 'w'), ensure_ascii=False)


def theirs_start(pairs):
    return pairs[0][1][0][1]


if __name__ == '__main__':
    main()
