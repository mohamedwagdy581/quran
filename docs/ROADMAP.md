# Quran app roadmap

Agreed design: interactive prototype v3 (claude.ai artifact "بروتوتايب تطبيق القرآن الكريم").
Architecture: clean architecture + Cubit, same layout as `dimah_erp`
(`lib/app`, `lib/core`, `lib/features/<f>/{data,domain,view/{cubit,pages,sections,widgets}}`).

Rule: one plan at a time. Each plan ends with `flutter analyze` clean, tests green,
the app running on a device, and a stop to review before the next plan.
Package versions are checked against current docs when each phase starts.

Status: ✅ done · 🟡 written, not yet built · ⬜ not started

## Plan 1 — Foundation
| Phase | Scope | Status |
|---|---|---|
| 1.1 | Toolchain: Gradle 9 / AGP 9 / Kotlin 2, Java 17, release signing via `key.properties`, iOS 15 | ✅ |
| 1.2 | Legacy Dart data → JSON assets (azkar, names, mobasharon, sadaka, quran_hafs) | ✅ |
| 1.3 | `core/`: config, storage, theme (light/dark), settings cubit, utils | ✅ |
| 1.4 | `main.dart` → `app/` → `AppDI` → go_router `StatefulShellRoute` with 4 tabs (Quran, Azkar, Prayer, Tasbeeh) + settings route; delete legacy `lib/layout, models, modules, shared, style` → **first successful build** | ✅ |
| 1.5 | Lints clean, first tests (9 passing), debug build on Android emulator + iOS simulator | ✅ |

## Plan 2 — Quran reading
| Phase | Scope | Status |
|---|---|---|
| 2.1 | Domain + data (fix surah-name bug in draft repo), parsing in an isolate, unit tests | ✅ |
| 2.2 | Home: surah / juz index, "continue where you stopped" card | ✅ |
| 2.3 | Verse reader: correct basmala rule, ayah sheet (bookmark, copy, share), font A−/A+ | ✅ |
| 2.4 | Mushaf mode: page by page (604 pages), juz/page footer | ✅ |
| 2.5 | Search (normalized Arabic, surah names + all 6236 ayahs) | ✅ |
| 2.6 | Bookmarks (many) + auto last-read, persisted | ✅ |

## Plan 3 — Audio & reciters
| Phase | Scope | Status |
|---|---|---|
| 3.1 | Reciter catalog (8 to start), per-ayah audio, player bar, highlight + auto-scroll of the playing ayah | ✅ |
| 3.2 | Play surah / single ayah / from ayah, repeat ayah, background playback + lock-screen controls | ✅ |
| 3.3 | Downloads manager: per surah / juz per reciter, Wi-Fi only option, storage screen | ✅ per surah per reciter + storage screen; Wi-Fi-only option not done (needs connectivity_plus) |

## Plan 4 — Khatma, sharing, tafsir
| Phase | Scope | Status |
|---|---|---|
| 4.1 | Khatma planner: duration (15/30/60/90 days), daily wird by pages, day grid, streak | ✅ |
| 4.2 | Daily wird reminder (local notifications) | ✅ |
| 4.3 | Share ayah as image (backgrounds, branded footer) | ✅ |
| 4.4 | Tafsir (Muyassar first) + word meanings, offline; source license confirmed before bundling | ✅ Al-Mukhtasar from QuranEnc API, cached per surah on first open, source credited; word meanings not done |

## Plan 5 — Azkar
| Phase | Scope | Status |
|---|---|---|
| 5.1 | Categories + reader with per-zikr counter, progress, "done today" state | ✅ |
| 5.2 | Today's progress (morning/evening), zikr of the day, morning/evening reminders | ✅ reminders live in Settings (wird + morning + evening) |
| 5.3 | New sections: Quranic duas, prophetic duas, ruqyah, situational azkar (sourced content) | ✅ |
| 5.4 | Names of Allah (fix to 99), Mobasharon, Sadaka screens | ✅ |

## Plan 6 — Tasbeeh
| Phase | Scope | Status |
|---|---|---|
| 6.1 | 8 phrases + custom phrase, targets 33/100/1000/∞, progress ring, haptics | ✅ |
| 6.2 | Persisted stats: today, rounds, all-time, per phrase | ✅ |

## Plan 7 — Prayer
| Phase | Scope | Status |
|---|---|---|
| 7.1 | Location (GPS + manual city fallback), prayer times by calculation method, next-prayer countdown | ✅ |
| 7.2 | Adhan notifications: full adhan / takbir / notification / silent, muezzin choice, pre-alert, per-prayer toggle (Android exact alarms) | ✅ full adhan by a chosen muezzin on Android; takbir dropped (recordings must stay uncut) |
| 7.3 | Qibla compass with calibration hint and distance to Makkah | ✅ |
| 7.4 | Hijri calendar: occasions, white days, Mon/Thu fasting reminder, ±1 day offset | ✅ |
| 7.5 | Nearest mosque: opens Google Maps (no API key, no cost) | ✅ |
| 7.6 | Ramadan mode (imsakiya, Ramadan khatma, duas) + zakat calculator | ✅ |

Notes:
- Times: `adhan_dart` (offline). Default method from the device time zone; picking a city sets that country's method.
- Alerts are planned 10 days ahead (≤56 pending, iOS keeps 64) and topped up on every launch and settings change.
  If the app isn't opened for 10+ days the alerts stop — acceptable for v1; a background refresh can come later.
- Android asks for `SCHEDULE_EXACT_ALARM` only from the adhan settings; without it alerts are inexact.
- Imsak = fajr − 10 min (common practice, labelled as precaution).

## Plan 8 — Settings & home widgets
| Phase | Scope | Status |
|---|---|---|
| 8.1 | Settings screen complete (theme, font, reading mode, adhan, downloads, about/contact/privacy) | ✅ privacy link points to `AppConfig.privacyPolicyUrl`; the policy text itself is 9.2 |
| 8.2 | Home screen widgets: next prayer, daily wird, ayah of the day (Android first, then iOS) | ✅ Android verified on device; iOS verified in the simulator gallery + deep link |

Notes:
- Package `home_widget`. Flutter writes the data (`HomeWidgetSync`) on launch, when the app goes to background and on resume.
- Prayer widget gets 7 days of times so it stays right without opening the app; Android also schedules
  a widget refresh just after each prayer, iOS builds a timeline entry for each one.
- Ayah of the day is rendered in Flutter as a PNG (only Flutter has the Mushaf font), 3 days ahead, from a fixed list of short ayahs.
- Tapping a widget opens `quranapp://open?to=<route>` → the go_router `redirect` sends it to the route.
- Android widgets are Java (`android/app/src/main/java/.../widgets/`) because the app module has no Kotlin plugin.
- iOS: `QuranWidgets` extension (SwiftUI, iOS 17), App Group `group.com.mohamedwagdy4153.quran`.
  **Before a real-device / TestFlight build, register the App Group in the Apple developer account
  for both bundle ids (app + `.QuranWidgets`).**
- The iOS simulator's SpringBoard sometimes crashes when adding any widget (`SBHRippleSimulation`, Apple bug) — test on a device.

## Plan 9 — Release
| Phase | Scope | Status |
|---|---|---|
| 9.1 | Splash, launcher icons, app name, version | ✅ `flutter_launcher_icons` (adaptive icon, green background) + `flutter_native_splash`; sources in `assets/icon/`; version 1.0.0+1 |
| 9.2 | Privacy policy (location + notifications), Play Data safety form | ✅ `docs/PRIVACY.md` (AR + EN), Data safety answers in `docs/RELEASE.md`, iOS `PrivacyInfo.xcprivacy` for app + widget |
| 9.3 | Widget + integration tests on the main flows, performance pass | ✅ `integration_test/main_flows_test.dart` passes on the iOS simulator; release cold start 0.45 s on Samsung S25 Ultra |
| 9.4 | Signed AAB, store listing (screenshots from the prototype screens), internal testing track | 🟡 release AAB builds (debug-signed until `key.properties` exists); listing text in `docs/RELEASE.md`; upload key, screenshots and Play upload are with the owner |

## Plan 10 — Closed-testing update 1.0.2+3 (around 2026-12-22, day 7)
- [x] Search results: each surah/ayah in its own card.
- [x] Surah repeat: 1–99 times or endless, chosen in the player's repeat sheet; remembered.
- [x] Morning azkar salawat ×10: already there (item 22, «اللَّهُمَّ صَلِّ وَسَلِّمْ وَبَارِكْ على نَبِيِّنَا مُحمَّد»), so nothing was added.
- [x] Auto-next: optional (off by default); each surah plays its repeats, then the next one starts. The reader follows.
- Must-haves: repeat-same-surah and auto-next. Custom count is nice-to-have.

## Plan 11 — 1.0.3+4
- [x] 15 more reciters from EveryAyah (12 murattal, 3 mujawwad): 23 in total.
- [x] «أذان من موبايلك»: the user picks an audio file; local plugin `packages/adhan_sound`.
  - Android 10+: copied to MediaStore `Alarms/Warif`, plays in full. iOS: first 29 s converted to `Library/Sounds`.
- [x] Tafsir source shows its QuranEnc version.
- [x] iOS: player froze after the second pass of a repeated surah (engine stuck on `completed`); real-audio test in `integration_test/recitation_audio_test.dart`.
- [x] Surah repeat applies to the chosen surah only; «كرر كل السور بنفس العدد» repeats the following ones too (off by default).
- [x] Android: adhan by a muezzin. Ali Mulla is bundled and the default; the other 40 IslamHouse recordings are downloaded on demand (separate choice for Fajr).
  - Written permission (Dec 2026): recordings unmodified, muezzin and "Source: IslamHouse.com" named. `Muezzin.all` lists them.
  - `res/raw/keep.xml` stops the release build from stripping the bundled sound.
- [x] Android 16 muted every new alert while an older one was in the shade (it auto-groups ungrouped notifications and marks them silent): all notifications now set a `groupKey`.
- [ ] iPhone: muezzins are hidden (`Muezzin.supported`) until IslamHouse agrees to cutting under 30 s. Takbir-only alerts need the same agreement.
- [ ] Nasser Al-Qatami: not on IslamHouse, needs his own permission.

## Plan 12 — 1.0.4+5
- [x] Mushaf page styles: «وارِف» (default, unchanged) and «مزخرف», a full page inside our own ornamented frame. Chosen in Settings or from the reader's palette button.
- [x] QuranEnc translations: English, French, Urdu, Indonesian, Turkish. Off by default, downloaded per surah, with footnotes and credit.
  - Allowed by email (Dec 2026) while the app is free and ad-free. `tool/check_quranenc.sh` checks the versions before each release.
- [x] Reader: the أ− / أ+ buttons take the bar's text colour (they were nearly black on green).
- Known: a translation that finishes downloading while the user scrolls can shift the ayah being read, once per surah.

## Plan 13 — «مصحف التجويد» (moved into 1.0.4 on the owner's decision, 2026-12-26)
- The ornamented page with tajweed colours and a legend: a third, optional page style. The default is unchanged.
- [x] Data: `assets/data/tajweed.json`, built by `tool/tajweed/build_tajweed.py` from `cpfair/quran-tajweed`
  (CC BY 4.0, credited in the app and README). The Mushaf text is not changed.
- [x] Our own colours, not those of any printed mushaf.
- Not coloured: tafkheem (not in the source), a natural madd written with a full letter, rules between two
  ayahs, and the words drawn as one glyph under the sajdah line. A glyph that joins letters takes one colour.
- [x] 1.0.5+9: page 287 compared with a coloured mushaf the owner sent, and the noon, meem, ghunnah and qalqalah rules
  checked over the whole Quran with separate code. Fixed: letters that are sounded were grey (the lam or ra after a
  noon or tanween, letters joined to a silent lam), and ikhfa coloured the next letter too.
- [ ] Review by a qualified tajweed reader, before the release goes to users (owner).

## Plan 14 — 1.0.5+6
Spec and plan: `docs/superpowers/*/2026-12-28-warif-1.0.5*`. Upload before 2027-01-20 (Ramadan is expected 2027-02-08).
- [x] Fasting reminders on Hijri dates; silent in Ramadan, on both Eids and in tashreeq.
- [x] Ramadan reminders: suhoor, iftar, taraweeh, odd nights of the last ten.
- [x] Friday: Surah Al-Kahf.
- [x] Prayer card: tap the date for Hijri ⇄ Gregorian. Date converter in the Hijri calendar.
- `PrayerAlerts.refresh()` plans adhan (ids 100–199) and seasonal (300–399) alerts together: iOS keeps 64 in all.
- Known: when a country completes 30 days and Umm al-Qura has 29, day 30 has no reminders unless the offset is changed.
- [x] 1.0.5+7: printed 15-line pages in all three styles, heavier letters, A+ zoom, onward arrows, more prayer cards.
- [x] 1.0.5+8: keep the screen on in the reader, go to page or juz, picture guide (`assets/images/guide`, retake when a screen changes).
- [x] New users start with mushaf pages in the «وارِف» style (owner, 2026-12-29); a saved choice is kept.
- Next, 1.1: English interface, backup of bookmarks and khatma.

## Plan 15 — 1.0.6 (plan: `docs/superpowers/plans/2027-01-01-warif-1.0.6.md`, upload about 2027-01-20)
- [x] Search: every match, narrowed by surah or juz with the matches in each.
- [x] Evening nudge only while the day's wird is unread (ids 200–206).
- [x] Fasting and qada log on the Hijri calendar.
- [x] Recite from memory: hidden words, shown by word or ayah; mistakes kept for review.
- [x] Fixed: the khatma day number slipped by one after summer time started.
- [x] Formal Arabic everywhere, the guide on first run, «الجديد في وارِف» after each update (plan: `2027-01-02-warif-1.0.6-polish.md`).
- [x] Eight store pictures in one design, to upload with 1.0.6.
- [ ] Voice reveal: try `quran-asr-tiny` with the owner's voice on the iPhone; check the training-data licences first.
- [ ] Release: version 1.0.6+10, QuranEnc version check, AAB, notes.

## Ideas — later versions (after 1.0.2)
- [ ] Stories of the prophets (قصص الأنبياء): text and/or audio.
- [ ] Tajweed rules (الأحكام والتجويد).
- [ ] Lectures library (ندوات / مكتبة).
- Sources: free and openly licensed first; paid only if unavoidable. Confirm each license before bundling, and credit the source (as with the QuranEnc tafsir).

## Decisions
- Removed the «صدقة جارية» tile, page and data (it listed personal names); ships in 1.0.1+2, replaced by an «أذكار الصلاة» tile (Hisn chapters 16–24, 26, 32, 33).
- App name **وارف (Warif)** and logo "shady tree over an open mushaf" (decided 2026-12-15).
  "القرآن الكريم" is used by dozens of store apps and the old book icon looked like a stock icon.
  Icon sources: `assets/icon/warif_icon.svg` (square, for launchers) and `assets/icon/warif_tile.svg` (rounded tile).
  The Quran tab keeps the title "القرآن الكريم"; only the app name changed.
- Names of Allah: fixed to 99 (Tirmidhi list): #29 was a duplicate "الحكيم" → "الحكم"; added "المحصي" and "المقدّم".
- WhatsApp contact: `966546969881` (in `AppConfig.whatsappNumber`).
- Tafsir (Plan 4.4):
  - v1 ships **Al-Mukhtasar fi Tafsir al-Quran** (Tafsir Center for Quranic Studies) from QuranEnc.
    QuranEnc terms allow republishing if: text unmodified, source (QuranEnc.com) and version credited,
    copy kept updated to the latest version, notes reported back, no inappropriate ads next to it.
    Terms: https://quranenc.com/en/home/about/conditions
  - **Al-Tafsir al-Muyassar** (King Fahd Complex) is added only after written permission from the Complex
    (its developer platform page is offline; public sources call it a waqf that needs attribution, no official licence text found).
  - Show the source name and version under every tafsir; never edit the text.

- Android `compileSdk` is 37 (flutter_local_notifications 23 / androidx.core 1.19 need it); targetSdk stays Flutter's default.
- Reminders use inexact daily alarms; only the adhan asks for exact alarms (Android).
- Location permission is coarse (city level) — enough for prayer times and qibla.

## Open questions
- Closed testing plan (12+ testers, 14 days): collect real feedback from testers in week 1, ship one
  update (versionCode 2+) that acts on it around day 7, and keep notes of what was asked and changed.
  Play's production-access form asks how testers were engaged and what feedback changed the app.
- Play: is an older app already published under `com.mohamedwagdy4153.quran`? If yes, reuse its upload key and start above its versionCode.
- The privacy-policy link points at `docs/PRIVACY.md` on GitHub `main`: it works once this branch is merged and pushed.
- Audio: v1 streams/downloads per-ayah MP3s from everyayah.com (8 reciters). The site publishes no licence page;
  before release, confirm with the site (or switch to a source with written terms).
- Adhan audio: ✅ IslamHouse (see Plan 11).
