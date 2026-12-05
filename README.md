<div align="center">

# 📖 Quran & Azkar

**An Arabic-first Islamic companion app: the full Holy Quran, daily Azkar and a Tasbeeh counter in one clean experience.**

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white)
![BLoC](https://img.shields.io/badge/State-Cubit-8A2BE2?style=flat-square)
![Platforms](https://img.shields.io/badge/Platforms-Android%20%7C%20iOS-success?style=flat-square)

</div>

<!-- SCREENSHOTS: add 3-4 images in /screenshots and paste the gallery here -->

## ✨ Features

- **Full Quran reader** using the Hafs script, with Arabic verse numbering and smooth jump-to-surah navigation
- **Daily Azkar**: morning & evening remembrances with detail screens
- **Tasbeeh (Sebha)**: a digital counter that saves your progress
- **99 Names of Allah**, the **Ten Promised Paradise** and **Sadaqah** sections
- **Custom curved bottom navigation** drawn with `CustomPainter`
- Settings, share the app, and **contact via WhatsApp**
- Native splash screen and fully **RTL** Arabic UI

## 🧱 Tech stack

| Layer | Tools |
|---|---|
| State management | `flutter_bloc` (Cubit) |
| Local storage | `shared_preferences` |
| Networking | `dio` |
| UI | `scrollable_positioned_list`, custom painters, custom Arabic fonts |
| Integrations | `share_plus`, `url_launcher`, `whatsapp_unilink`, `flutter_native_splash` |

## 📂 Project structure

```
lib/
├── layout/        # Home layout & navigation
├── modules/       # quran · azkar · sebha · settings · contact_us
├── models/        # Azkar, Names of Allah, ...
├── shared/        # components, constants, network (cubit, local, remote)
└── style/         # colors, icons, theme
```

## 🚀 Getting started

```bash
git clone https://github.com/mohamedwagdy581/quran.git
cd quran
flutter pub get
flutter run
```

## 👤 Author

**Mohamed Wagdy**, Flutter & iOS Developer · [GitHub](https://github.com/mohamedwagdy581) · [Email](mailto:mohamedwagdy2030@outlook.com)
