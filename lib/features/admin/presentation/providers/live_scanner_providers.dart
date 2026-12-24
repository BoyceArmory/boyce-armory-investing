import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/ticker_outlook_model.dart';
import '../../../../core/providers/auth_state_provider.dart';
import '../../../scanner/presentation/providers/outlook_providers.dart';

typedef OpsDocument = Map<String, dynamic>;
typedef OpsCollection = Map<String, OpsDocument>;

// Null is unverified, not a missing document or an empty collection.
final opsConfigProvider = StreamProvider.autoDispose
    .family<OpsDocument?, String>((ref, name) {
      if (!ref.watch(isAdminProvider) ||
          ref.watch(currentFirebaseUserProvider) == null) {
        return Stream.value(null);
      }
      return FirebaseFirestore.instance
          .collection('system_config')
          .doc(name)
          .snapshots(includeMetadataChanges: true)
          .map(
            (s) => s.metadata.isFromCache || s.metadata.hasPendingWrites
                ? null
                : s.data() ?? <String, dynamic>{},
          );
    });

final opsCollectionProvider = StreamProvider.autoDispose
    .family<OpsCollection?, String>((ref, name) {
      if (!ref.watch(isAdminProvider) ||
          ref.watch(currentFirebaseUserProvider) == null) {
        return Stream.value(null);
      }
      return FirebaseFirestore.instance
          .collection(name)
          .snapshots(includeMetadataChanges: true)
          .map(
            (s) => s.metadata.isFromCache || s.metadata.hasPendingWrites
                ? null
                : {for (final doc in s.docs) doc.id: doc.data()},
          );
    });

T? verifiedOpsValue<T>(AsyncValue<T?> value) =>
    value.isLoading || value.hasError ? null : value.asData?.value;

DateTime? opsTimestamp(Object? raw, DateTime now) {
  final t = raw is String && RegExp(r'T.*(?:Z|[+-]\d{2}:?\d{2})$').hasMatch(raw)
      ? DateTime.tryParse(raw)
      : null;
  return t != null && !t.isAfter(now) ? t : null;
}

Object? opsNested(Object? map, String key) => map is Map ? map[key] : null;

DateTime? opsReadAt(OpsDocument data, String tf, DateTime now) =>
    opsTimestamp(opsNested(opsNested(data['tfs'], tf), 'at'), now);

DateTime? opsPulseAt(OpsDocument data, DateTime now) =>
    opsTimestamp(opsNested(data['live'], 'updatedAt'), now);

List<String> opsWatchlist(OpsDocument config) {
  final raw = config['symbols'];
  final symbols = raw is List
      ? raw.whereType<String>().where((s) => s.isNotEmpty).toSet().toList()
      : <String>[];
  return symbols.isEmpty ? kDefaultWatchlist : symbols;
}

bool opsRecent(DateTime? at, DateTime now, Duration limit) =>
    at != null && !at.isAfter(now) && now.difference(at) <= limit;

enum ProductionFeedState { closed, awaiting, recent, delayed }

/// Mirrors backend 90-minute silence window; closed sessions never alarm.
/// Recent is not proof of delivery for each symbol or timeframe.
ProductionFeedState productionFeedState(DateTime? last, DateTime now) {
  if (!marketOpenAt(now)) return ProductionFeedState.closed;
  final ny = nyTime(now);
  final sessionStart = DateTime.utc(ny.year, ny.month, ny.day, 9, 30);
  if (opsRecent(last, now, const Duration(minutes: 90)) &&
      !nyTime(last!).isBefore(sessionStart)) {
    return ProductionFeedState.recent;
  }
  return ny.difference(sessionStart) <= const Duration(minutes: 90)
      ? ProductionFeedState.awaiting
      : ProductionFeedState.delayed;
}
