import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/ticker_outlook_model.dart';
import '../../../../core/providers/auth_state_provider.dart';
import '../../data/outlook_repository.dart';

final Provider<OutlookRepository> outlookRepositoryProvider =
    Provider<OutlookRepository>((Ref ref) => OutlookRepository());

/// "admin" or "all". Defaults to admin-only until an admin flips it.
final StreamProvider<String> outlookVisibilityProvider =
    StreamProvider<String>((Ref ref) {
  if (ref.watch(currentFirebaseUserProvider) == null) {
    return Stream<String>.value('admin');
  }
  return ref.watch(outlookRepositoryProvider).streamVisibility();
});

/// Whether this user should see the Outlook cards at all.
final Provider<bool> canSeeOutlookProvider = Provider<bool>((Ref ref) {
  if (ref.watch(isAdminProvider)) return true;
  final bool premium = ref.watch(hasPremiumAccessProvider);
  final String vis = ref.watch(outlookVisibilityProvider).asData?.value ?? 'admin';
  return premium && vis == 'all';
});

final StreamProvider<List<TickerOutlook>> tickerOutlooksProvider =
    StreamProvider<List<TickerOutlook>>((Ref ref) {
  if (!ref.watch(canSeeOutlookProvider)) {
    return Stream<List<TickerOutlook>>.value(<TickerOutlook>[]);
  }
  return ref.watch(outlookRepositoryProvider).streamAll();
});

final StreamProviderFamily<TickerOutlook?, String> tickerOutlookProvider =
    StreamProvider.family<TickerOutlook?, String>(
  (Ref ref, String symbol) =>
      ref.watch(outlookRepositoryProvider).streamOne(symbol),
);

final StreamProviderFamily<List<OutlookAlert>, String> outlookAlertsProvider =
    StreamProvider.family<List<OutlookAlert>, String>(
  (Ref ref, String symbol) =>
      ref.watch(outlookRepositoryProvider).streamAlerts(symbol),
);

/// Ticks once a minute so LIVE / NOT UPDATING / MARKET CLOSED stay current.
final StreamProvider<DateTime> outlookClockProvider = StreamProvider<DateTime>(
  (Ref ref) async* {
    yield DateTime.now();
    yield* Stream<DateTime>.periodic(const Duration(minutes: 1), (_) => DateTime.now());
  },
);

/// Cards sorted strongest first (day call + agreeing week / 15m / 5m reads),
/// keeping the watchlist order for ties. SPY and QQQ live in the header.
final Provider<AsyncValue<List<TickerOutlook>>> sortedOutlooksProvider =
    Provider<AsyncValue<List<TickerOutlook>>>((Ref ref) {
  return ref.watch(tickerOutlooksProvider).whenData((List<TickerOutlook> list) {
    final List<TickerOutlook> sorted = List<TickerOutlook>.of(list)
      ..sort((TickerOutlook a, TickerOutlook b) {
        final int s = b.strength.compareTo(a.strength);
        return s != 0 ? s : a.rank.compareTo(b.rank);
      });
    return sorted;
  });
});

final StreamProvider<List<String>> outlookWatchlistProvider =
    StreamProvider<List<String>>(
  (Ref ref) => ref.watch(outlookRepositoryProvider).streamWatchlist(),
);
