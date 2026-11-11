import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../app/config/app_config.dart';
import '../../firebase_options.dart';

/// Initializes Firebase once at startup.
///
/// Firebase is skipped in demo mode and on desktop platforms that FlutterFire
/// has not been configured for. Auth then falls back to the legacy API so the
/// app still starts (Windows is the main use case).
class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool initialized = false;
  static Object? lastError;

  static Future<void> initialize() async {
    if (AppConfig.useMock || !AppConfig.useFirebaseAuth) return;

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      initialized = true;
    } catch (error, stack) {
      lastError = error;
      initialized = false;
      debugPrint('Firebase was not initialized: $error');
      debugPrintStack(stackTrace: stack);
    }
  }
}
