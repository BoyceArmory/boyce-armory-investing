import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/models/ticker_outlook_model.dart';

/// Dec 17 2026: Firestore reads for the per-ticker Outlook cards.
/// Collections are written by the backend; see firestore.rules for who
/// can read them (admins always, premium users once visibility = "all").
class OutlookRepository {
  OutlookRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> get _config =>
      _db.collection('system_config').doc('outlook');

  Stream<List<TickerOutlook>> streamAll() {
    return _db
        .collection('ticker_outlooks')
        .orderBy('rank')
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> s) => s.docs
            .map((QueryDocumentSnapshot<Map<String, dynamic>> d) =>
                TickerOutlook.fromMap(d.id, d.data()))
            .where((TickerOutlook o) => o.rank < 999)
            .toList());
  }

  Stream<TickerOutlook?> streamOne(String symbol) {
    return _db
        .collection('ticker_outlooks')
        .doc(symbol.toUpperCase())
        .snapshots()
        .map((DocumentSnapshot<Map<String, dynamic>> d) =>
            d.exists ? TickerOutlook.fromMap(d.id, d.data()!) : null);
  }

  Stream<List<OutlookAlert>> streamAlerts(String symbol, {int limit = 30}) {
    return _db
        .collection('ticker_outlooks')
        .doc(symbol.toUpperCase())
        .collection('alerts')
        .orderBy('at', descending: true)
        .limit(limit)
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> s) => s.docs
            .map((QueryDocumentSnapshot<Map<String, dynamic>> d) =>
                OutlookAlert.fromMap(d.id, d.data()))
            .toList());
  }

  /// "admin" (default) or "all".
  Stream<String> streamVisibility() {
    return _config.snapshots().map(
          (DocumentSnapshot<Map<String, dynamic>> d) =>
              (d.data()?['visibility'] as String?) == 'all' ? 'all' : 'admin',
        );
  }

  Future<void> setVisibility(String visibility, {String? uid}) {
    return _config.set(<String, dynamic>{
      'visibility': visibility == 'all' ? 'all' : 'admin',
      'updatedAt': DateTime.now().toUtc().toIso8601String(),
      if (uid != null) 'updatedBy': uid,
    });
  }

  DocumentReference<Map<String, dynamic>> get _watchlist =>
      _db.collection('system_config').doc('watchlist');

  /// Admin-edited watchlist; empty when the backend default list is in use.
  Stream<List<String>> streamWatchlist() {
    return _watchlist.snapshots().map((DocumentSnapshot<Map<String, dynamic>> d) {
      final Object? raw = d.data()?['symbols'];
      return raw is List ? raw.whereType<String>().toList() : const <String>[];
    });
  }

  Future<void> saveWatchlist(List<String> symbols, {String? uid}) {
    return _watchlist.set(<String, dynamic>{
      'symbols': symbols,
      'updatedAt': DateTime.now().toUtc().toIso8601String(),
      if (uid != null) 'updatedBy': uid,
    });
  }
}
