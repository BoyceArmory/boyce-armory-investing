import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../presentation/providers/outlook_providers.dart';

const scannerWatchlistLimit = 60;
final _ticker = RegExp(r'^[A-Z][A-Z.\-]{0,9}$');

/// Reject rather than silently dropping a typo, duplicate or empty override.
List<String> parseScannerWatchlist(String input) {
  final symbols = input
      .trim()
      .toUpperCase()
      .split(RegExp(r'[\s,]+'))
      .where((s) => s.isNotEmpty)
      .toList();
  if (symbols.isEmpty) {
    throw const FormatException('Enter at least one ticker.');
  }
  if (symbols.length > scannerWatchlistLimit) {
    throw const FormatException('Maximum 60 tickers.');
  }
  final seen = <String>{};
  for (final symbol in symbols) {
    if (!_ticker.hasMatch(symbol)) {
      throw FormatException('Invalid ticker: $symbol');
    }
    if (!seen.add(symbol)) throw FormatException('Duplicate ticker: $symbol');
  }
  return symbols;
}

class WatchlistChange {
  WatchlistChange(List<String> before, List<String> after)
    : added = after.where((s) => !before.contains(s)).toList(),
      removed = before.where((s) => !after.contains(s)).toList(),
      reordered = !const ListEquality<String>().equals(before, after);
  final List<String> added;
  final List<String> removed;
  final bool reordered;
}

bool scannerHasOverride(Map<String, dynamic> config) =>
    config['symbols'] is List && (config['symbols'] as List).isNotEmpty;

List<String> scannerEditorSymbols(Map<String, dynamic> config) {
  if (!scannerHasOverride(config)) return List.of(kDefaultWatchlist);
  return (config['symbols'] as List).map((s) => s.toString()).toList();
}

bool sameScannerConfig(
  Map<String, dynamic> expected,
  Map<String, dynamic>? actual,
) => const DeepCollectionEquality().equals(
  expected,
  actual ?? <String, dynamic>{},
);

class ScannerSettingsRepository {
  ScannerSettingsRepository(this.db);
  final FirebaseFirestore db;

  /// Keep the existing backend/client shape and guard against a stale editor.
  Future<void> _write(
    String doc,
    Map<String, dynamic> expected,
    Map<String, dynamic> fields,
    String uid,
  ) async {
    final ref = db.collection('system_config').doc(doc);
    await db.runTransaction((tx) async {
      final snapshot = await tx.get(ref);
      if (!sameScannerConfig(expected, snapshot.data())) {
        throw StateError('Settings changed elsewhere. Reload and try again.');
      }
      tx.set(ref, {
        ...fields,
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
        'updatedBy': uid,
      });
    });
  }

  Future<void> saveWatchlist(
    Map<String, dynamic> expected,
    List<String> symbols,
    String uid,
  ) {
    final validated = parseScannerWatchlist(symbols.join(','));
    if (!const ListEquality<String>().equals(validated, symbols)) {
      throw const FormatException('Use normalized ticker symbols.');
    }
    return _write('watchlist', expected, {'symbols': validated}, uid);
  }

  Future<void> saveVisibility(
    Map<String, dynamic> expected,
    String visibility,
    String uid,
  ) {
    if (!{'admin', 'all'}.contains(visibility)) {
      throw const FormatException('Invalid scanner access.');
    }
    return _write('outlook', expected, {'visibility': visibility}, uid);
  }
}

final scannerSettingsRepositoryProvider = Provider<ScannerSettingsRepository>(
  (ref) => ScannerSettingsRepository(FirebaseFirestore.instance),
);
