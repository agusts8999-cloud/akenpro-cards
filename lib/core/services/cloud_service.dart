import 'package:flutter/foundation.dart';

/// Guarded Firebase scaffold — no-op when google-services.json is absent.
class CloudService {
  bool _initialized = false;
  bool get isAvailable => _initialized;

  Future<void> initialize() async {
    try {
      // Firebase init requires google-services.json in android/app/
      // Uncomment when config is provided:
      // await Firebase.initializeApp();
      // await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
      _initialized = false;
      debugPrint('CloudService: Firebase not configured, running offline.');
    } catch (e) {
      debugPrint('CloudService init failed: $e');
      _initialized = false;
    }
  }
}
