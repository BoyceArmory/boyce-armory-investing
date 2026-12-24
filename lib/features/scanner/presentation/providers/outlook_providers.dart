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
  // Dec 18: every watchlist ticker gets a card, even before its first read
  // or direction call (the backend only creates the doc on first data).
  final List<String> saved =
      ref.watch(outlookWatchlistProvider).asData?.value ?? const <String>[];
  return ref.watch(tickerOutlooksProvider).whenData(
    (list) => applyScannerWatchlist(list, saved),
  );
});

/// A saved nonempty override controls the visible universe even when an old
/// removed ticker still has a ranked Firestore document. History remains stored.
/// With no override, preserve observed cards because Render can use an env list.
List<TickerOutlook> applyScannerWatchlist(List<TickerOutlook> list, List<String> saved) {
  final watch = saved.isEmpty ? kDefaultWatchlist : saved;
  final active = saved.isEmpty ? list : list.where((o) => watch.contains(o.symbol)).toList();
  final have = active.map((o) => o.symbol).toSet();
  return <TickerOutlook>[
    ...active,
    for (int i = 0; i < watch.length; i++)
      if (!have.contains(watch[i]))
        TickerOutlook.fromMap(watch[i], <String,dynamic>{'symbol': watch[i], 'rank': i}),
  ]..sort((a,b) {
    final s = b.strength.compareTo(a.strength);
    return s != 0 ? s : a.rank.compareTo(b.rank);
  });
}

final StreamProvider<List<String>> outlookWatchlistProvider =
    StreamProvider<List<String>>(
  (Ref ref) => ref.watch(outlookRepositoryProvider).streamWatchlist(),
);

/// The backend's built-in watchlist (watchlist-policy.ts), used when no list
/// has been saved to system_config/watchlist.
const List<String> kDefaultWatchlist = <String>[
  'SPY', 'AAPL', 'NFLX', 'AMZN', 'META', 'QQQ', 'AVGO', 'V', 'MSFT',
  'PLTR', 'TSLA', 'NVDA', 'ANT', 'SPCX', 'COHR', 'CAT', 'HD', 'UNH',
];