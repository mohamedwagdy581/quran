import 'package:flutter/foundation.dart';

/// Turns any thrown object into a message that is safe to show the user.
abstract final class AppError {
  static String message(Object error) {
    if (kDebugMode) debugPrint('AppError: $error');
    return 'حدث خطأ غير متوقع، حاول مرة أخرى';
  }
}
