import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import '../constants/app_constants.dart';

/// Signature for the tap handler the app supplies. Called when:
///   - User taps a notification while the app is backgrounded
///     (FirebaseMessaging.onMessageOpenedApp).
///   - User taps a notification that cold-started the app
///     (FirebaseMessaging.instance.getInitialMessage()).
///
/// The handler should inspect `message.data['kind']` and route accordingly.
typedef PushTapHandler = void Function(RemoteMessage message);

/// Firebase Cloud Messaging service.
///
/// - Requests notification permission.
/// - Fetches the device FCM token.
/// - Registers it with Firestore under `device_tokens/{token}` so the backend
///   can fan out push notifications.
/// - Listens for token refreshes.
/// - Routes notification taps through the supplied [PushTapHandler] so the
///   app can deep-link into the right screen (e.g. ADMIN BUYS chat room).
class MessagingService {
  MessagingService({
    FirebaseMessaging? messaging,
    FirebaseFirestore? firestore,
  })  : _messaging = messaging ?? FirebaseMessaging.instance,
        _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseMessaging _messaging;
  final FirebaseFirestore _db;

  /// Tap handler the host widget can swap in. We set it from app.dart once
  /// the router is available so this service stays UI-agnostic.
  PushTapHandler? _onTap;

  /// Tracks which uid the foreground/token-refresh listeners are currently
  /// attached for. Stored so account switches deactivate the previous
  /// subscriptions instead of stacking new ones on top - the leak that
  /// caused notification taps to navigate the router N times after N
  /// account switches.
  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _foregroundSub;
  StreamSubscription<RemoteMessage>? _openedSub;
  bool _coldStartHandled = false;
  String? _activeUid;
  int _registrationGeneration = 0;
  bool _permissionGranted = false;
  bool _tokenRegistered = false;
  bool _tokenFetchInFlight = false;

  bool _isCurrent(String uid, int generation) =>
      _activeUid == uid && _registrationGeneration == generation;

  /// Configure the notification-tap handler. Safe to call multiple times —
  /// the most recent handler wins. Called from app.dart once GoRouter is
  /// available so the service stays UI-agnostic.
  void setTapHandler(PushTapHandler handler) {
    _onTap = handler;
  }

  /// Returns the FCM token if granted, otherwise null.
  ///
  /// Idempotent across account switches: cancels any previous
  /// subscriptions before attaching new ones. Without this, signing
  /// out and back in (or switching accounts) doubled every FCM
  /// listener, so a single push tap would call the router N times
  /// after N sign-in cycles.
  /// Returns true if the OS-level notification permission is currently
  /// granted (authorized or provisional). False if denied or not
  /// determined. Cheap — no request prompt, just an inspection of the
  /// current state. Used by the home-screen banner to surface a re-
  /// prompt when the user has revoked permission post-install.
  Future<bool> isPushPermissionGranted() async {
    try {
      final s = await _messaging.getNotificationSettings();
      return s.authorizationStatus == AuthorizationStatus.authorized ||
          s.authorizationStatus == AuthorizationStatus.provisional;
    } catch (_) {
      // If FCM isn't initialised yet (shouldn't happen post-bootstrap)
      // treat permission as unknown-good so we don't spam users with a
      // banner during a transient probe failure.
      return true;
    }
  }

  Future<String?> initForUser(String uid) async {
    final int generation = ++_registrationGeneration;
    _activeUid = uid;
    _permissionGranted = false;
    _tokenRegistered = false;
    _tokenFetchInFlight = false;
    try {
      await _cancelListeners();
      if (!_isCurrent(uid, generation)) return null;

      final NotificationSettings settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      if (!_isCurrent(uid, generation)) return null;
      _permissionGranted =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
              settings.authorizationStatus == AuthorizationStatus.provisional;
      if (!_permissionGranted) return null;

      // Let FlutterFire manage the native notification delegate; retain the
      // previous foreground alert, badge and sound behavior from AppDelegate.
      try {
        if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
          await _messaging
              .setForegroundNotificationPresentationOptions(
                alert: true,
                badge: true,
                sound: true,
              )
              .timeout(const Duration(seconds: 5));
        }
      } catch (_) {
        debugPrint('Boyce messaging: foreground presentation unavailable');
      }
      if (!_isCurrent(uid, generation)) return null;

      // Attach listeners before getting the token. APNs can be late on iOS,
      // and an initial FCM failure must not disable notification routing.
      _tokenRefreshSub = _messaging.onTokenRefresh.listen((String token) {
        unawaited(_persistIfCurrent(uid, generation, token));
      }, onError: (Object error, StackTrace stack) {
        debugPrint('Boyce messaging: token refresh stream error');
      });
      _foregroundSub = FirebaseMessaging.onMessage.listen((RemoteMessage msg) {
        if (kDebugMode) debugPrint('FCM foreground notification received');
      });
      _openedSub =
          FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage msg) {
        if (_isCurrent(uid, generation)) _onTap?.call(msg);
      });

      if (!_coldStartHandled) {
        try {
          final RemoteMessage? initial = await _messaging
              .getInitialMessage()
              .timeout(const Duration(seconds: 5));
          if (!_isCurrent(uid, generation)) return null;
          _coldStartHandled = true;
          if (initial != null) {
            unawaited(
                Future<void>.delayed(const Duration(milliseconds: 400), () {
              if (_isCurrent(uid, generation)) _onTap?.call(initial);
            }));
          }
        } catch (_) {
          debugPrint('Boyce messaging: initial notification unavailable');
        }
      }

      return await _registerToken(uid, generation);
    } catch (_) {
      debugPrint('Boyce messaging: initialization unavailable; continuing');
      return null;
    }
  }

  Future<String?> _registerToken(String uid, int generation) async {
    if (!_isCurrent(uid, generation) ||
        !_permissionGranted ||
        _tokenFetchInFlight ||
        _tokenRegistered) {
      return null;
    }
    _tokenFetchInFlight = true;
    try {
      // APNs registration is asynchronous, particularly on a clean install.
      // Do not call getToken before APNs has provided its device token.
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
        String? apnsToken;
        for (int attempt = 0; attempt < 12; attempt++) {
          if (!_isCurrent(uid, generation)) return null;
          apnsToken = await _messaging
              .getAPNSToken()
              .timeout(const Duration(seconds: 3));
          if (apnsToken != null) break;
          await Future<void>.delayed(const Duration(milliseconds: 500));
        }
        if (apnsToken == null) {
          debugPrint(
              'Boyce messaging: APNs token pending; will retry on resume');
          return null;
        }
      }
      if (!_isCurrent(uid, generation)) return null;
      final String? token =
          await _messaging.getToken().timeout(const Duration(seconds: 10));
      if (token != null) await _persistIfCurrent(uid, generation, token);
      return token;
    } catch (_) {
      debugPrint('Boyce messaging: token registration deferred');
      return null;
    } finally {
      if (_isCurrent(uid, generation)) _tokenFetchInFlight = false;
    }
  }

  Future<void> _persistIfCurrent(
      String uid, int generation, String token) async {
    if (!_isCurrent(uid, generation) || !_permissionGranted) return;
    try {
      await _persistToken(uid: uid, token: token)
          .timeout(const Duration(seconds: 10));
      if (_isCurrent(uid, generation)) _tokenRegistered = true;
    } catch (_) {
      debugPrint('Boyce messaging: token persistence deferred');
    }
  }

  /// Retry a previously delayed token registration without installing more
  /// listeners or displaying the permission prompt again.
  Future<void> retryTokenForUser(String uid) async {
    await _registerToken(uid, _registrationGeneration);
  }

  /// Invalidate pending work when signing out; don't persist another user's
  /// token or route their messages into the signed-out app.
  Future<void> stopForUser() async {
    _registrationGeneration++;
    _activeUid = null;
    _permissionGranted = false;
    _tokenRegistered = false;
    _tokenFetchInFlight = false;
    try {
      await _cancelListeners();
    } catch (_) {
      debugPrint('Boyce messaging: listener cleanup unavailable');
    }
  }

  Future<void> _cancelListeners() async {
    final StreamSubscription<String>? token = _tokenRefreshSub;
    final StreamSubscription<RemoteMessage>? foreground = _foregroundSub;
    final StreamSubscription<RemoteMessage>? opened = _openedSub;
    _tokenRefreshSub = null;
    _foregroundSub = null;
    _openedSub = null;
    await Future.wait<void>(<Future<void>>[
      if (token != null) token.cancel(),
      if (foreground != null) foreground.cancel(),
      if (opened != null) opened.cancel(),
    ]);
  }

  Future<void> _persistToken({required String uid, required String token}) {
    return _db.collection(FirestoreCollections.deviceTokens).doc(token).set({
      'token': token,
      'uid': uid,
      'active': true,
      'platform': defaultTargetPlatform.name,
      'updatedAt': DateTime.now().toIso8601String(),
    }, SetOptions(merge: true));
  }

  Future<void> deactivate(String token) {
    return _db.collection(FirestoreCollections.deviceTokens).doc(token).set({
      'active': false,
      'updatedAt': DateTime.now().toIso8601String(),
    }, SetOptions(merge: true));
  }
}
