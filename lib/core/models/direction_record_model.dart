// Dec 19 2026: direction-call track record (stock direction only, no options).
// Served by GET /api/market/direction-record and the `deskDirection` field of
// GET /api/market/home-overview. Backend: direction.logic.ts deskSummary/deskRecord.

double? _n(Object? v) => v is num ? v.toDouble() : null;

class DeskCall {
  const DeskCall({
    this.id = '',
    required this.symbol,
    required this.label,
    required this.up,
    required this.horizon,
    required this.price,
    this.calledAt,
    required this.open,
    this.result,
    this.movePct,
    this.calledWayPct,
  });

  factory DeskCall.fromJson(Map<String, dynamic> j) => DeskCall(
        id: (j['id'] ?? '').toString(),
        symbol: (j['symbol'] ?? '').toString(),
        label: (j['label'] ?? j['engine'] ?? '').toString(),
        up: j['dir'] != 'DOWN',
        horizon: (j['horizon'] ?? '').toString(),
        price: _n(j['price']) ?? 0,
        calledAt: DateTime.tryParse((j['calledAt'] ?? '').toString())?.toLocal(),
        open: j['status'] != 'graded',
        result: j['result'] as String?,
        movePct: _n(j['movePct']),
        calledWayPct: _n(j['calledWayPct']),
      );

  final String id;
  final String symbol;
  final String label;
  final bool up;
  final String horizon;
  final double price;
  final DateTime? calledAt;
  final bool open;

  /// "hit", "miss" or "flat" once graded.
  final String? result;

  /// The stock's own close-to-close move over the window, %.
  final double? movePct;

  /// The move in the called direction, % (positive = went the called way).
  final double? calledWayPct;

  String get dirWord => up ? 'UP' : 'DOWN';
  String get windowLabel {
    if (horizon == 'day') return 'by the close';
    final int? n = int.tryParse(horizon.replaceAll('d', ''));
    return n == null ? horizon : '$n days';
  }

  String get resultWord => switch (result) {
        'hit' => 'Hit',
        'miss' => 'Miss',
        'flat' => 'Flat',
        _ => 'Open',
      };
}

class DeskDirection {
  const DeskDirection({
    this.graded = 0,
    this.open = 0,
    this.hit = 0,
    this.miss = 0,
    this.flat = 0,
    this.hitPct,
    this.baselinePct,
    this.minCallsForVerdict = 30,
    this.avgBestPct,
    this.avgWorstPct,
    this.best,
    this.worst,
  });

  factory DeskDirection.fromJson(Map<String, dynamic> j) => DeskDirection(
        graded: (j['graded'] as num?)?.toInt() ?? 0,
        open: (j['open'] as num?)?.toInt() ?? 0,
        hit: (j['hit'] as num?)?.toInt() ?? 0,
        miss: (j['miss'] as num?)?.toInt() ?? 0,
        flat: (j['flat'] as num?)?.toInt() ?? 0,
        hitPct: _n(j['hitPct']),
        baselinePct: _n(j['baselinePct']),
        minCallsForVerdict: (j['minCallsForVerdict'] as num?)?.toInt() ?? 30,
        avgBestPct: _n(j['avgBestPct']),
        avgWorstPct: _n(j['avgWorstPct']),
        best: j['best'] is Map<String, dynamic> ? DeskCall.fromJson(j['best'] as Map<String, dynamic>) : null,
        worst: j['worst'] is Map<String, dynamic> ? DeskCall.fromJson(j['worst'] as Map<String, dynamic>) : null,
      );

  final int graded;
  final int open;
  final int hit;
  final int miss;
  final int flat;
  final double? hitPct;
  final double? baselinePct;
  final int minCallsForVerdict;
  final double? avgBestPct;
  final double? avgWorstPct;
  final DeskCall? best;
  final DeskCall? worst;

  bool get enoughForVerdict => graded >= minCallsForVerdict;

  /// "Beating the baseline", "Below the baseline", or "Collecting: 4 of 30 calls".
  String get verdict {
    if (!enoughForVerdict) return 'Collecting: $graded of $minCallsForVerdict graded calls';
    if (hitPct == null || baselinePct == null) return '';
    return hitPct! > baselinePct! ? 'Beating the baseline' : 'Below the baseline';
  }
}

class DirectionRecord {
  const DirectionRecord({required this.summary, required this.calls, this.asOf});

  factory DirectionRecord.fromJson(Map<String, dynamic> j) => DirectionRecord(
        summary: j['summary'] is Map<String, dynamic>
            ? DeskDirection.fromJson(j['summary'] as Map<String, dynamic>)
            : const DeskDirection(),
        calls: (j['calls'] as List?)?.whereType<Map<String, dynamic>>().map(DeskCall.fromJson).toList() ??
            const <DeskCall>[],
        asOf: DateTime.tryParse((j['asOf'] ?? '').toString())?.toLocal(),
      );

  final DeskDirection summary;
  final List<DeskCall> calls;
  final DateTime? asOf;
}
