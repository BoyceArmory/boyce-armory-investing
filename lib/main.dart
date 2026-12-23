import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/services/firebase_service.dart';
import 'core/startup/startup_gate.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Install handlers before any asynchronous services start. The reporter
  // itself must never throw, even when Firebase Core failed to initialize.
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    unawaited(_recordError(
        details.exception, details.stack ?? StackTrace.current,
        fatal: true));
  };
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    unawaited(_recordError(error, stack, fatal: true));
    return true;
  };

  debugPrint('Boyce startup: Dart entered');
  // Do not make first paint depend on Firebase, Crashlytics, orientation,
  // remote notifications, auth, or backend connectivity.
  runApp(
    StartupGate(
      initialize: _initialize,
      onError: (Object error, StackTrace stack) {
        unawaited(_recordError(error, stack, fatal: false));
      },
      child: const ProviderScope(child: BoyceArmoryApp()),
    ),
  );
  unawaited(_setOrientation());
}

Future<void> _setOrientation() async {
  try {
    await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
      DeviceOrientation.portraitUp,
    ]);
  } catch (error, stack) {
    await _recordError(error, stack, fatal: false);
  }
}

Future<void> _initialize() async {
  debugPrint('Boyce startup: initializing Firebase Core');
  // FirebaseService coalesces concurrent initialization attempts, so Retry
  // cannot start a second default Firebase app if the first is still pending.
  await FirebaseService.init().timeout(const Duration(seconds: 15));
  debugPrint('Boyce startup: Firebase Core ready');

  // Crash reporting is optional and never gates authentication or rendering.
  unawaited(_configureCrashlytics());
}

Future<void> _configureCrashlytics() async {
  try {
    await FirebaseCrashlytics.instance
        .setCrashlyticsCollectionEnabled(!kDebugMode)
        .timeout(const Duration(seconds: 5));
    debugPrint('Boyce startup: Crashlytics configured');
  } catch (_) {
    debugPrint('Boyce startup: Crashlytics unavailable; continuing');
  }
}

Future<void> _recordError(Object error, StackTrace stack,
    {required bool fatal}) async {
  // Keep a local diagnostic even if native Firebase isn't configured yet.
  debugPrint('Boyce application error: ${error.runtimeType}');
  if (kDebugMode) debugPrint('$error\n$stack');
  try {
    if (!FirebaseService.isReady || kDebugMode) return;
    await FirebaseCrashlytics.instance
        .recordError(error, stack, fatal: fatal)
        .timeout(const Duration(seconds: 5));
  } catch (_) {
    // In particular, never recurse into the uncaught-error handler here.
    debugPrint('Boyce startup: error reporter unavailable');
  }
}
