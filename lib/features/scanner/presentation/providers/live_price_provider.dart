import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/api_providers.dart';

/// Live underlying price for a single symbol.
///
/// Unused since Scalp mode (0DTE) was removed in July 2026 — the only
/// caller was the scalp meta strip. Left in place (no remaining callers,
/// harmless) rather than deleted.
///
/// Polling cadence: 15 seconds. autoDispose so the timer is torn down the
/// second the card scrolls offscreen.
///
/// Endpoint: GET /api/market/quote/{symbol} -> { price, ... }
///
/// Returns null until the first fetch resolves, and on every failure so
/// the UI can fall back to the snapshot price on the alert payload.
final AutoDisposeStreamProviderFamily<double?, String> livePriceProvider =
    StreamProvider.autoDispose.family<double?, String>((Ref ref, String symbol) {
  final apiClient = ref.watch(apiClientProvider);
  final controller = StreamController<double?>();

  Future<void> tick() async {
    try {
      final json = await apiClient.getJson('/api/market/quote/$symbol');
      final raw = json['price'];
      final double? price = raw is num ? raw.toDouble() : null;
      if (!controller.isClosed) controller.add(price);
    } catch (_) {
      if (!controller.isClosed) controller.add(null);
    }
  }

  // Fire immediately, then every 15 seconds. The first emission gives the
  // card a fresh price within ~half a second of the user opening the
  // screen; the timer keeps it fresh while they look at it.
  tick();
  final timer = Timer.periodic(const Duration(seconds: 15), (_) => tick());

  ref.onDispose(() {
    timer.cancel();
    controller.close();
  });

  return controller.stream;
});

/// Dec 18 2026: price + day % move for the Scanner ticker cards.
/// Same endpoint as [livePriceProvider], polled every 60 seconds (cards are
/// many, so slower than the old single-symbol strip). autoDispose: only
/// cards on screen poll. Emits null until the first answer and on failure.
typedef LiveQuote = ({double price, double? changePct});

final AutoDisposeStreamProviderFamily<LiveQuote?, String> liveQuoteProvider =
    StreamProvider.autoDispose.family<LiveQuote?, String>((Ref ref, String symbol) {
  final apiClient = ref.watch(apiClientProvider);
  final controller = StreamController<LiveQuote?>();

  Future<void> tick() async {
    try {
      final json = await apiClient.getJson('/api/market/quote/$symbol');
      final Object? p = json['price'];
      final Object? c = json['changePct'];
      if (!controller.isClosed) {
        controller.add(p is num ? (price: p.toDouble(), changePct: c is num ? c.toDouble() : null) : null);
      }
    } catch (_) {
      if (!controller.isClosed) controller.add(null);
    }
  }

  tick();
  final timer = Timer.periodic(const Duration(seconds: 60), (_) => tick());
  ref.onDispose(() {
    timer.cancel();
    controller.close();
  });
  return controller.stream;
});
