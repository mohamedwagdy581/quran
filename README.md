<div align="center">

<img src="docs/screenshots/icon.png" width="96" alt="Warif app icon">

# وارِف · Warif

**Quran, Azkar & Adhan: an Arabic-first Islamic companion app with no ads and no sign-up.**

The full Hafs Mushaf works offline. Around it: recitations from 23 reciters, the Al-Mukhtasar tafsir, a khatma planner, Hisn al-Muslim azkar, a tasbeeh counter, prayer times with adhan alerts, qibla and home-screen widgets.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3-0175C2?style=flat-square&logo=dart&logoColor=white)
![Architecture](https://img.shields.io/badge/Clean_Architecture-Cubit-8A2BE2?style=flat-square)
![Platforms](https://img.shields.io/badge/Android%20%7C%20iOS-success?style=flat-square)
[![Google Play](https://img.shields.io/badge/Google_Play-live-414141?style=flat-square&logo=googleplay&logoColor=white)](https://play.google.com/store/apps/details?id=com.mohamedwagdy4153.quran)
![License](https://img.shields.io/badge/License-MIT-yellow?style=flat-square)

<img src="docs/screenshots/home.jpg" width="15%" alt="Quran home"> <img src="docs/screenshots/reader.jpg" width="15%" alt="Mushaf page"> <img src="docs/screenshots/tafsir.jpg" width="15%" alt="Tafsir"> <img src="docs/screenshots/azkar.jpg" width="15%" alt="Azkar"> <img src="docs/screenshots/prayer.jpg" width="15%" alt="Prayer times"> <img src="docs/screenshots/sebha.jpg" width="15%" alt="Tasbeeh">

</div>

## ✨ Features

### 📖 Quran
- The full Mushaf in the Hafs script. Read it **verse by verse** or **page by page** (604 pages), with a juz and page footer.
- Index by surah and juz, plus a "continue where you stopped" card.
- **Search** across all 6,236 ayahs and the surah names, with normalized Arabic. Narrow the matches by surah or juz, with a count for each.
- **Recite from memory**: the words of the chosen ayahs are hidden on the page and shown word by word or ayah by ayah, with mistakes kept for review.
- A picture guide for new users, a jump to any page or juz, and a screen that stays on while reading.
- Many bookmarks, and the last-read position saved automatically.
- Share an ayah as an image, with several backgrounds.
- **Translations** of the meanings under each ayah (off by default): English, French, Urdu, Indonesian and Turkish, from QuranEnc, with their footnotes.
- **Three mushaf page styles**: the plain page, an ornamented frame, or the frame with tajweed colours and their legend. All three keep the 15 lines of the printed Madinah Mushaf; A+ enlarges the text.
- **Tafsir** under every ayah, from Al-Mukhtasar (QuranEnc). Each surah is cached after its first open.
- A **khatma planner** (15, 30, 60 or 90 days) with a daily wird, a progress grid, a streak and a reminder, plus an evening nudge only if the day's wird is unread.

### 🎧 Recitation
- **23 reciters** with per-ayah audio. The playing ayah is highlighted and scrolled into view.
- Play a surah, a single ayah or from any ayah, and repeat an ayah.
- **Background playback** with lock-screen and notification controls.
- Download surahs per reciter for offline listening, with a storage screen.

### 🤲 Azkar
- Morning, evening and sleep azkar, prayer azkar and situational azkar from **Hisn al-Muslim**, plus Quranic and prophetic duas and ruqyah.
- A counter on every zikr, today's progress and a zikr of the day.
- Morning and evening reminders.
- The **99 Names of Allah** and the **Ten Promised Paradise**.

### 📿 Tasbeeh
- 8 phrases plus your own, with targets of 33, 100, 1000 or unlimited.
- A progress ring and haptics.
- Saved stats: today, rounds, all-time and per phrase.

### 🕌 Prayer
- Prayer times computed **offline** from GPS or a chosen city, with a next-prayer countdown.
- **Adhan alerts** per prayer, a choice of muezzin and a pre-alert.
- A **qibla compass** with the distance to Makkah.
- A Hijri calendar with occasions, white days and a Hijri ⇄ Gregorian converter.
- **Seasonal reminders**: Mondays and Thursdays, white days, Ashura, Arafah and Shawwal; suhoor, iftar, taraweeh and the last ten nights in Ramadan.
- A **fasting and qada log** on the Hijri calendar, kept on the device.
- Ramadan mode (imsakiya, Ramadan khatma and duas), a zakat calculator and a nearest-mosque link.

### 📱 Home-screen widgets
Next prayer, today's wird and the ayah of the day, on **Android and iOS**.

### 🔒 Privacy
No ads, no accounts and no analytics. **No data leaves the device**: settings, bookmarks and progress live only on the phone. See the [privacy policy](docs/PRIVACY.md).

## 🧱 Tech stack

| Area | Tools |
|---|---|
| Architecture | Clean Architecture per feature (`data` · `domain` · `view`), static DI |
| State | `flutter_bloc` (Cubit) + `equatable` |
| Navigation | `go_router` with a `StatefulShellRoute` (4 tabs) and deep links from widgets |
| Audio | `just_audio` + `just_audio_background` |
| Prayer & time | `adhan_dart`, `geolocator`, `flutter_compass`, `hijri`, `timezone` |
| Notifications | `flutter_local_notifications` (exact alarms on Android) |
| Widgets | `home_widget`, native Java (Android) and SwiftUI WidgetKit (iOS) |
| Storage | `shared_preferences`, `path_provider` |
| UI | Material 3, light and dark themes, full RTL, a dedicated Mushaf font |

## 📂 Project structure

```
lib/
├── app/          # App widget, router, DI wiring
├── core/         # config, di, notifications, routing, settings, storage, ui, utils, widgets
└── features/
    ├── quran/        ├── recitation/   ├── tafsir/      ├── khatma/
    ├── azkar/        ├── sebha/        ├── prayer/      ├── qibla/
    ├── hijri/        ├── ramadan/      ├── zakat/       ├── reminders/
    ├── share_image/  ├── home_widgets/ └── settings/
```

Each feature follows `data/ (datasources, repos)` → `domain/ (models, repos)` → `view/ (cubit, pages, sections, widgets)`.

## ✅ Quality

- `flutter analyze` runs clean.
- **410 unit and widget tests**, plus an integration test of the main flows.

```bash
flutter test
flutter test integration_test   # on a device or simulator
```

## 🚀 Getting started

```bash
git clone https://github.com/mohamedwagdy581/quran.git
cd quran
flutter pub get
flutter run
```

Release builds on Android need `android/key.properties`, which points to your own upload keystore. The file is git-ignored.

## 🙏 Content sources

- Quran text: the Hafs script, bundled with the app.
- Page layout: the line breaks of the Madinah Mushaf, from the [Quran.com](https://quran.com) API (`tool/mushaf_lines`).
- Tafsir: **Al-Mukhtasar fi Tafsir al-Quran** from [QuranEnc.com](https://quranenc.com). The text is shown unchanged.
- Tajweed rules: [cpfair/quran-tajweed](https://github.com/cpfair/quran-tajweed), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), moved onto this app's Mushaf font by `tool/tajweed/build_tajweed.py`.
- Translations: [QuranEnc.com](https://quranenc.com), shown unchanged with their title and version.
- Adhan: recordings from [IslamHouse.com](https://islamhouse.com/ar/audios/808260/), used unchanged with their permission.
- Recitations: [EveryAyah.com](https://everyayah.com).
- Azkar: *Hisn al-Muslim*.

## 👤 Author

**Mohamed Wagdy**, Flutter & iOS Developer · [Portfolio](https://mohamedwagdy581.github.io) · [GitHub](https://github.com/mohamedwagdy581) · [Email](mailto:mohamedwagdy2030@outlook.com)

Released under the [MIT License](LICENSE).
