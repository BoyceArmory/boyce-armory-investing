import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import '../../firebase_options.dart';

/// One-time Firebase bootstrap. Concurrent callers share the same attempt.
class FirebaseService {
  FirebaseService._();

  static bool _initialized = false;
  static Future<void>? _inFlight;

  static Future<void> init() {
    if (_initialized) return Future<void>.value();
    // Assign the future before initialization executes. A timed-out UI may
    // retry while this attempt is still running; it will await the same work.
    return _inFlight ??= Future<void>.microtask(_initialize);
  }

  static Future<void> _initialize() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _initialized = true;
    } finally {
      // A completed error is retryable; successful callers use _initialized.
      _inFlight = null;
    }
  }

  static bool get isReady => _initialized;
}
