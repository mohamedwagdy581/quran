"""Downloads the page and line of every word of the Madinah mushaf from the
quran.com API into one JSON file: {"2:16": [[kind, page_v1, line_v1, page_v2,
line_v2], ...]}. Only positions are used; the app keeps its own Quran text.

    python3 tool/mushaf_lines/fetch_lines.py words.json
"""
import json
import sys
import time
import urllib.request
from concurrent.futures import ThreadPoolExecutor

URL = ("https://api.quran.com/api/v4/verses/by_chapter/{}?words=true&per_page=50&page={}"
       "&word_fields=line_v1,v1_page,line_v2,v2_page,text_uthmani")


def chapter(number):
    out, page = {}, 1
    while page:
        for attempt in range(4):
            try:
                req = urllib.request.Request(URL.format(number, page), headers={"User-Agent": "curl/8"})
                data = json.load(urllib.request.urlopen(req, timeout=40))
                break
            except OSError:
                if attempt == 3:
                    raise
                time.sleep(2 * (attempt + 1))
        for v in data["verses"]:
            out[v["verse_key"]] = [
                [w["char_type_name"], w["v1_page"], w["line_v1"], w["v2_page"], w["line_v2"], w["text_uthmani"]]
                for w in v["words"]
            ]
        page = data["pagination"]["next_page"]
    return out


if __name__ == "__main__":
    words = {}
    with ThreadPoolExecutor(4) as pool:
        for part in pool.map(chapter, range(1, 115)):
            words.update(part)
    assert len(words) == 6236, len(words)
    json.dump(words, open(sys.argv[1], "w"), ensure_ascii=False)
    print("ayahs:", len(words))
