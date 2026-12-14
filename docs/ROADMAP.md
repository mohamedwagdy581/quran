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
| Phase | Scope |
|---|---|
| 7.1 | Location (GPS + manual city fallback), prayer times by calculation method, next-prayer countdown |
| 7.2 | Adhan notifications: full adhan / takbir / notification / silent, muezzin choice, pre-alert, per-prayer toggle (Android exact alarms) |
| 7.3 | Qibla compass with calibration hint and distance to Makkah |
| 7.4 | Hijri calendar: occasions, white days, Mon/Thu fasting reminder, ±1 day offset |
| 7.5 | Nearest mosque: opens Google Maps (no API key, no cost) |
| 7.6 | Ramadan mode (imsakiya, Ramadan khatma, duas) + zakat calculator |

## Plan 8 — Settings & home widgets
| Phase | Scope |
|---|---|
| 8.1 | Settings screen complete (theme, font, reading mode, adhan, downloads, about/contact/privacy) |
| 8.2 | Home screen widgets: next prayer, daily wird, ayah of the day (Android first, then iOS) |

## Plan 9 — Release
| Phase | Scope |
|---|---|
| 9.1 | Splash, launcher icons, app name, version |
| 9.2 | Privacy policy (location + notifications), Play Data safety form |
| 9.3 | Widget + integration tests on the main flows, performance pass |
| 9.4 | Signed AAB, store listing (screenshots from the prototype screens), internal testing track |

## Decisions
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
- Reminders use inexact daily alarms, so no exact-alarm permission is requested.

## Open questions
- Audio: v1 streams/downloads per-ayah MP3s from everyayah.com (8 reciters). The site publishes no licence page;
  before release, confirm with the site (or switch to a source with written terms).
