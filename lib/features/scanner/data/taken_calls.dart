import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/auth_state_provider.dart';
import '../../../core/services/analytics_service.dart';

/// Dec 19 2026: "I took it" - the direction calls a user says they traded.
/// Stored on users/{uid}.takenCalls as { callId: ISO time tapped }, so the
/// Track Record can show the user's own record from the same graded calls.
class TakenCallsService {
  TakenCallsService({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;
  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _user(String uid) => _db.collection('users').doc(uid);

  Stream<Set<String>> stream(String uid) => _user(uid).snapshots().map((DocumentSnapshot<Map<String, dynamic>> s) {
        final Map<dynamic, dynamic> raw = (s.data()?['takenCalls'] as Map?) ?? const <dynamic, dynamic>{};
        return raw.keys.map((dynamic k) => k.toString()).toSet();
      });

  Future<void> setTaken(String uid, String callId, bool taken) {
    AnalyticsService.callTaken(callId, taken);
    if (taken) {
      return _user(uid).set(<String, dynamic>{
        'takenCalls': <String, dynamic>{callId: DateTime.now().toUtc().toIso8601String()},
      }, SetOptions(merge: true));
    }
    return _user(uid).update(<Object, Object?>{
      FieldPath(<String>['takenCalls', callId]): FieldValue.delete(),
    });
  }
}

final Provider<TakenCallsService> takenCallsServiceProvider =
    Provider<TakenCallsService>((Ref ref) => TakenCallsService());

final StreamProvider<Set<String>> takenCallsProvider = StreamProvider<Set<String>>((Ref ref) {
  final user = ref.watch(currentFirebaseUserProvider);
  if (user == null) return Stream<Set<String>>.value(const <String>{});
  return ref.watch(takenCallsServiceProvider).stream(user.uid);
});
