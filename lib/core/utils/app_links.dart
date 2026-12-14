import 'dart:io' show Platform;

import 'package:in_app_review/in_app_review.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';

/// Every outgoing action of the app (share, rate, contact, open link).
abstract final class AppLinks {
  static Future<void> shareText(String text) =>
      SharePlus.instance.share(ShareParams(text: text));

  static Future<void> shareApp() => shareText(
        '${AppConfig.appName}\n'
        'مصحف كامل وأذكار وسبحة، بدون إنترنت:\n'
        '${AppConfig.playStoreUrl}',
      );

  /// Opens the store page; falls back to the web listing.
  static Future<void> rateApp() async {
    final review = InAppReview.instance;
    if (Platform.isIOS && AppConfig.appStoreId.isEmpty) {
      await openUrl(AppConfig.playStoreUrl);
      return;
    }
    await review.openStoreListing(appStoreId: AppConfig.appStoreId);
  }

  static Future<bool> openUrl(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  static Future<bool> email({String subject = ''}) => launchUrl(
        Uri(
          scheme: 'mailto',
          path: AppConfig.supportEmail,
          query: 'subject=${Uri.encodeComponent(subject)}',
        ),
      );

  static bool get hasWhatsapp => AppConfig.whatsappNumber.isNotEmpty;

  static Future<bool> whatsapp({String message = ''}) => openUrl(
        'https://wa.me/${AppConfig.whatsappNumber}'
        '?text=${Uri.encodeComponent(message)}',
      );
}
