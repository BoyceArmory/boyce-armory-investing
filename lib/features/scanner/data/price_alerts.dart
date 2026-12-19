import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/api_providers.dart';

// Dec 19 2026: user price alerts ("tell me when NVDA reaches $150").
// Stored and checked by the backend (/api/price-alerts) against the
// 1-minute Pulse feed; one push when the price is touched, then the alert
// is off. Watchlist tickers only, up to 20 active per user.

class PriceAlert {
  const PriceAlert({
    required this.id,
    required this.symbol,
    required this.price,
    required this.dir,
    required this.status,
    this.createdAt,
    this.hitAt,
    this.hitPrice,
  });

  factory PriceAlert.fromMap(Map<String, dynamic> m) => PriceAlert(
        id: m['id'] as String? ?? '',
        symbol: (m['symbol'] as String? ?? '').toUpperCase(),
        price: (m['price'] as num?)?.toDouble() ?? 0,
        dir: m['dir'] as String? ?? 'above',
        status: m['status'] as String? ?? 'active',
        createdAt: DateTime.tryParse(m['createdAt'] as String? ?? ''),
        hitAt: DateTime.tryParse(m['hitAt'] as String? ?? ''),
        hitPrice: (m['hitPrice'] as num?)?.toDouble(),
      );

  final String id;
  final String symbol;
  final double price;

  /// 'above' or 'below' the price when it was set.
  final String dir;

  /// 'active' or 'hit'.
  final String status;
  final DateTime? createdAt;
  final DateTime? hitAt;
  final double? hitPrice;

  bool get isActive => status == 'active';
  bool get isAbove => dir == 'above';
}

class PriceAlertsRepository {
  PriceAlertsRepository(this._ref);
  final Ref _ref;

  Future<List<PriceAlert>> list(String symbol) async {
    final Map<String, dynamic> json =
        await _ref.read(apiClientProvider).getJson('/api/price-alerts?symbol=${Uri.encodeComponent(symbol)}');
    final List<dynamic> items = json['items'] as List<dynamic>? ?? const <dynamic>[];
    return items
        .whereType<Map<dynamic, dynamic>>()
        .map((Map<dynamic, dynamic> m) => PriceAlert.fromMap(Map<String, dynamic>.from(m)))
        .toList();
  }

  Future<void> create(String symbol, double price) async {
    await _ref.read(apiClientProvider).postJson(
      '/api/price-alerts',
      body: <String, dynamic>{'symbol': symbol, 'price': price},
    );
  }

  Future<void> cancel(String id) async {
    await _ref.read(apiClientProvider).deleteJson('/api/price-alerts/$id');
  }
}

final Provider<PriceAlertsRepository> priceAlertsRepositoryProvider =
    Provider<PriceAlertsRepository>((Ref ref) => PriceAlertsRepository(ref));

final AutoDisposeFutureProviderFamily<List<PriceAlert>, String> priceAlertsProvider =
    FutureProvider.autoDispose.family<List<PriceAlert>, String>(
  (Ref ref, String symbol) => ref.watch(priceAlertsRepositoryProvider).list(symbol),
);

/// Plain-English reason for a failed create.
String priceAlertError(Object e) {
  final String s = e.toString();
  if (s.contains('too_many_alerts')) return 'You have 20 active price alerts. Remove one first.';
  if (s.contains('not_on_watchlist')) return 'Price alerts work on watchlist tickers only.';
  return 'Could not set the alert. Try again.';
}
