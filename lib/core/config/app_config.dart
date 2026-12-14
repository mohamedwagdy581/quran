/// Static app configuration (store ids, contact channels, links).
///
/// Keep every value that differs between brands or releases here,
/// so features never hard-code them.
abstract final class AppConfig {
  static const appName = 'القرآن الكريم';

  /// Android applicationId / Play Store package name.
  static const androidPackage = 'com.mohamedwagdy4153.quran';

  /// Numeric App Store id; fill it in after the iOS app is created.
  static const appStoreId = '';

  static const supportEmail = 'mohamedwagdy4153@gmail.com';

  /// International format without "+" or spaces, e.g. 201001234567.
  /// Leave empty to hide the WhatsApp button.
  static const whatsappNumber = '966546969881';

  /// Public privacy policy page (required by Google Play).
  static const privacyPolicyUrl =
      'https://github.com/mohamedwagdy581/quran/blob/main/docs/PRIVACY.md';

  static const playStoreUrl =
      'https://play.google.com/store/apps/details?id=$androidPackage';
}
