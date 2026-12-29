import 'dart:async';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Centralized production-safe logger.
/// Emits console output only in debug mode and forwards non-fatal errors
/// to Firebase Crashlytics in release builds.
class AppLogger {
  AppLogger._();

  static void debug(String message, {String tag = 'Nefes+'}) {
    if (kDebugMode) {
      debugPrint('[$tag] $message');
    }
  }

  static void warning(String message, {String tag = 'Nefes+'}) {
    if (kDebugMode) {
      debugPrint('[$tag][WARN] $message');
    }
  }

  static void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String tag = 'Nefes+',
    bool fatal = false,
  }) {
    if (kDebugMode) {
      debugPrint('[$tag][ERROR] $message${error != null ? ' -> $error' : ''}');
      if (stackTrace != null) {
        debugPrint(stackTrace.toString());
      }
    } else if (!kIsWeb && error != null) {
      try {
        unawaited(
          FirebaseCrashlytics.instance.recordError(
            error,
            stackTrace,
            reason: '[$tag] $message',
            fatal: fatal,
          ),
        );
      } catch (_) {
        // Crashlytics may not be initialized yet during early startup
      }
    }
  }
}
