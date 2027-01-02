# Release guide

## Version
`pubspec.yaml` → `version: <name>+<build>`. Raise the build number on every upload
(Play rejects a versionCode it has seen; if an older version of this package is already on Play, start above its versionCode).

## Before every release
QuranEnc lets us show its texts while the app is free and ad-free, and asks us to keep them current:
run `tool/check_quranenc.sh`. If a version changed, update it in `lib/features/translation/domain/translation.dart`
(or `TafsirRepo.version`); translations are downloaded again by themselves.

Add the version and its additions to `lib/features/whats_new/release.dart`; a test fails until it is there.
All text users see, here and in the release notes, is formal Arabic (`test/app/formal_arabic_test.dart`).

## Android — signed AAB
1. Upload keystore (never committed; `android/.gitignore` ignores `key.properties`, `*.jks`, `*.keystore`).
   - Existing app on Play: use the same upload key.
   - New app: create one once and back it up outside the repo:
     ```bash
     keytool -genkey -v -keystore ~/keys/quran-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
     ```
2. `android/key.properties`:
   ```properties
   storePassword=...
   keyPassword=...
   keyAlias=upload
   storeFile=/absolute/path/to/quran-upload.jks
   ```
3. Build: `flutter build appbundle --release` → `build/app/outputs/bundle/release/app-release.aab`.
   Without `key.properties` the bundle is signed with the debug key (fine for local tests, Play rejects it).
4. Play Console → Testing → Internal testing → create release → upload the AAB.

## iOS
1. Apple Developer → Identifiers: `com.mohamedwagdy4153.quran` and `com.mohamedwagdy4153.quran.QuranWidgets`,
   both with the App Group `group.com.mohamedwagdy4153.quran`.
2. `flutter build ipa --release`, then upload with Xcode Organizer or Transporter → TestFlight.
3. After the App Store record exists, put its numeric id in `AppConfig.appStoreId` (used by "rate the app").
4. Privacy manifests: `ios/Runner/PrivacyInfo.xcprivacy`, `ios/QuranWidgets/PrivacyInfo.xcprivacy`
   (no tracking, no collected data, UserDefaults reasons CA92.1 + 1C8F.1).

## Privacy policy
`docs/PRIVACY.md`, linked from Settings through `AppConfig.privacyPolicyUrl`
(GitHub `main` branch — the link works once this branch is merged and pushed).

## Play Console — Data safety answers
| Question | Answer |
|---|---|
| Does the app collect or share any of the required user data types? | **No** |
| Location | Used on the device only (prayer times, qibla), never sent → not "collected" |
| Is all data encrypted in transit? | Yes (HTTPS to everyayah.com, quranenc.com) |
| Can users request data deletion? | No data leaves the device; uninstalling deletes it |
| Ads | No ads |
| Target audience | All ages; no data collection |
| Permissions to explain | Location (prayer times), notifications + exact alarms (adhan on time), foreground service media playback (recitation in background) |

`SCHEDULE_EXACT_ALARM` needs the "alarm / calendar" declaration in Play Console: the app is a prayer-time alarm.

## App Store — App Privacy
"Data Not Collected".

## Store listing draft (Arabic)
**الاسم:** وارف Warif — قرآن وأذكار وأذان

(No diacritics in the name: on 2027-01-02 Play found the app for «وارِف» but not for «وارف» or "warif".)

(Play allows 30 characters for the name; English listing name: "Warif: Quran, Azkar & Adhan".)

**وصف مختصر (80 حرفًا):** مصحف كامل دون إنترنت، وتلاوات، وتفسير، وأذكار، وسبحة، ومواقيت الصلاة والأذان.

**الوصف:**
«وارف» مصحف كامل برواية حفص بخط واضح، تقرؤه صفحةً صفحة كالمصحف المطبوع أو آيةً آية، ويعمل دون إنترنت.

- استمع إلى أي سورة أو آية بأصوات ٢٣ قارئًا، وحمّل التلاوات لتسمعها دون إنترنت.
- تفسير «المختصر» من QuranEnc لكل آية، وترجمات لمعاني القرآن.
- اختبر حفظك: تُخفى الآيات وتظهر كلمةً كلمة، وتُحفظ مواضع الخطأ للمراجعة.
- ختمة بورد يومي وتنبيه، وعلامات مرجعية، وبحث في كل آيات القرآن.
- أذكار الصباح والمساء والنوم وحصن المسلم والرقية، بعدّاد لكل ذكر.
- سبحة إلكترونية بأهداف وإحصائيات.
- مواقيت الصلاة حسب موقعك، والأذان بأصوات متعددة، واتجاه القبلة، والتقويم الهجري، وإمساكية رمضان، وحاسبة الزكاة.
- سجل الصيام والقضاء على التقويم الهجري.
- أدوات للشاشة الرئيسية: الصلاة القادمة، وورد اليوم، وآية اليوم.

بلا إعلانات، وبلا تسجيل، وبياناتك على هاتفك فقط.

**Screenshots:** eight pictures, 1080×1920, one design with a title each (mushaf, reciters, tafsir, memorisation,
prayer times, fasting, azkar and tasbeeh, khatma).

## Before every release
- Compare the version of each QuranEnc text with https://quranenc.com (tafsir: `TafsirRepo.version`, https://quranenc.com/en/browse/arabic_mokhtasar).
