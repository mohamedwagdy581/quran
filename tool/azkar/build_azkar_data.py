#!/usr/bin/env python3
"""Builds the sourced Azkar data files used by lib/features/azkar.

Run from the project root:  python3 tool/azkar/build_azkar_data.py

Outputs (all under assets/data/):
  hisn_almuslim.json   [{id, title, items: [{text, repeat}]}]  (all 132 chapters)
                       downloaded from https://www.hisnmuslim.com/api/ar/
  quran_duas.json      [{sura, aya, aya_to, sura_name, text, plain}]
                       built from quran_hafs.json; every dua is verified.
  ruqyah.json          {quran: [same shape as quran_duas], hisn_ids: [...]}
  azkar_sections.json  {situational: [hisn ids], prophetic: [hisn ids]}

No religious text is written by hand here: Hisn al-Muslim text comes from the
hisnmuslim.com API and Quran text from the bundled King Fahd Complex data.
"""

import json
import sys
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DATA = ROOT / 'assets' / 'data'
API = 'https://www.hisnmuslim.com/api/ar'
INDEX_URL = f'{API}/husn_ar.json'

# Hisn chapters already covered by assets/data/azkar.json (morning/evening,
# sleep, wakeup, mosque) or that are said inside the prayer itself
# (opening dua .. after-salam). They are left out of "أذكار المواقف".
COVERED_IDS = {27, 28, 1, 12, 13, 14, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25}

# "أدعية نبوية": Hisn chapters that are supplications for a need.
PROPHETIC_IDS = [
    34,   # الهم والحزن
    35,   # الكرب
    41,   # قضاء الدين
    26,   # الاستخارة
    129,  # الاستغفار والتوبة
    43,   # من استصعب عليه أمر
    53,   # من أصيب بمصيبة
    46,   # حينما يقع ما لا يرضاه
    44,   # من أذنب ذنبا
    36,   # لقاء العدو وذي السلطان
    37,   # من خاف ظلم السلطان
    40,   # وسوسة في الإيمان
    92,   # الخوف من الشرك
    82,   # الغضب
    24,   # الدعاء بعد التشهد الأخير قبل السلام
]

# Ruqyah chapters, matched by title in the downloaded data.
RUQYAH_TITLES = [
    'ما يعوذ به الأولاد',
    'الدعاء للمريض في عيادته',
    'ما يقول من أحس وجعا في جسده',
]

# Well-known Quranic duas: (sura, first aya, last aya). Consecutive ayahs of
# one dua are grouped; the group must contain "رب" to pass verification.
QURAN_DUAS = [
    (2, 127, 127), (2, 128, 128), (2, 201, 201), (2, 250, 250), (2, 286, 286),
    (3, 8, 8), (3, 9, 9), (3, 16, 16), (3, 38, 38), (3, 53, 53), (3, 147, 147),
    (3, 191, 194),
    (7, 23, 23), (7, 47, 47), (7, 126, 126),
    (10, 85, 86),
    (14, 40, 41),
    (17, 24, 24), (17, 80, 80),
    (18, 10, 10),
    (20, 25, 28), (20, 114, 114),
    (21, 83, 83), (21, 87, 87), (21, 89, 89),
    (23, 29, 29), (23, 97, 98), (23, 109, 109), (23, 118, 118),
    (25, 65, 66), (25, 74, 74),
    (26, 83, 85),
    (27, 19, 19),
    (28, 16, 16), (28, 24, 24),
    (40, 7, 9),
    (46, 15, 15),
    (59, 10, 10),
    (60, 4, 5),
    (66, 8, 8),
    (71, 28, 28),
]

# Quran part of the ruqyah; aya_to None = whole sura.
RUQYAH_QURAN = [
    (1, 1, 7), (2, 1, 5), (2, 255, 255), (2, 285, 286), (7, 117, 122),
    (10, 79, 82), (20, 65, 69), (23, 115, 118),
    (112, 1, None), (113, 1, None), (114, 1, None),
]


def fetch_json(url):
    url = url.replace('http://', 'https://')
    req = urllib.request.Request(url, headers={'User-Agent': 'azkar-data-builder'})
    with urllib.request.urlopen(req, timeout=60) as res:
        raw = res.read().decode('utf-8-sig')  # responses start with a BOM
    return json.loads(raw)


def download_hisn():
    index = fetch_json(INDEX_URL)['العربية']
    chapters = []
    for entry in index:
        cid = int(entry['ID'])
        url = entry['TEXT']
        # The index has at least one wrong link (86 -> 87.json); trust the ID.
        if not url.rstrip('/').endswith(f'/{cid}.json'):
            print(f'  note: chapter {cid} links to {url}, using {cid}.json')
            url = f'{API}/{cid}.json'
        body = fetch_json(url)
        items_raw = next(iter(body.values()))
        items = [
            {'text': ' '.join(i['ARABIC_TEXT'].split()), 'repeat': int(i.get('REPEAT') or 1)}
            for i in items_raw
            if i.get('ARABIC_TEXT', '').strip()
        ]
        title = ' '.join(entry['TITLE'].split())
        chapters.append({'id': cid, 'title': title, 'items': items})
        print(f'  {cid:3d} {title} ({len(items)})')
    return chapters


def build_ayah_groups(quran, groups, label, verify_rabb):
    by_key = {(a['sura_no'], a['aya_no']): a for a in quran}
    sura_len = {}
    for a in quran:
        sura_len[a['sura_no']] = max(sura_len.get(a['sura_no'], 0), a['aya_no'])
    kept, dropped = [], []
    for sura, first, last in groups:
        last = last or sura_len.get(sura, 0)
        ayahs = [by_key.get((sura, n)) for n in range(first, last + 1)]
        ref = f'{sura}:{first}' + (f'-{last}' if last != first else '')
        if not ayahs or any(a is None for a in ayahs):
            print(f'  DROP {label} {ref}: missing ayah')
            dropped.append(ref)
            continue
        plain = ' '.join(a['aya_text_emlaey'].strip() for a in ayahs)
        if verify_rabb and 'رب' not in plain:
            print(f'  DROP {label} {ref}: no "رب" in {plain[:60]}...')
            dropped.append(ref)
            continue
        kept.append({
            'sura': sura,
            'aya': first,
            'aya_to': last,
            'sura_name': ayahs[0]['sura_name_ar'],
            'text': ' '.join(a['aya_text'].strip() for a in ayahs),
            'plain': plain,
        })
    print(f'  {label}: kept {len(kept)}, dropped {len(dropped)} {dropped}')
    return kept, dropped


def write(name, data):
    path = DATA / name
    path.write_text(json.dumps(data, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    print(f'wrote {path.relative_to(ROOT)} ({path.stat().st_size} bytes)')


def main():
    print('Downloading Hisn al-Muslim...')
    chapters = download_hisn()
    if len(chapters) != 132:
        sys.exit(f'expected 132 chapters, got {len(chapters)}')
    write('hisn_almuslim.json', chapters)

    ids = {c['id'] for c in chapters}
    by_title = {c['title']: c['id'] for c in chapters}
    missing = [i for i in PROPHETIC_IDS if i not in ids]
    if missing:
        sys.exit(f'prophetic ids missing: {missing}')
    ruqyah_ids = []
    for t in RUQYAH_TITLES:
        if t not in by_title:
            sys.exit(f'ruqyah chapter not found: {t}')
        ruqyah_ids.append(by_title[t])

    situational = [c['id'] for c in chapters if c['id'] not in COVERED_IDS]
    write('azkar_sections.json', {'situational': situational, 'prophetic': PROPHETIC_IDS})

    print('Building Quran duas...')
    quran = json.loads((DATA / 'quran_hafs.json').read_text(encoding='utf-8'))
    duas, _ = build_ayah_groups(quran, QURAN_DUAS, 'dua', verify_rabb=True)
    write('quran_duas.json', duas)

    ruqyah_quran, dropped = build_ayah_groups(quran, RUQYAH_QURAN, 'ruqyah', verify_rabb=False)
    if dropped:
        sys.exit(f'ruqyah ayahs missing: {dropped}')
    write('ruqyah.json', {'quran': ruqyah_quran, 'hisn_ids': ruqyah_ids})


if __name__ == '__main__':
    main()
