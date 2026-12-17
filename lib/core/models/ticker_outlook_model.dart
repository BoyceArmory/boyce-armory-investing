// Dec 17 2026: per-ticker Outlook card. Written by the backend
// (backend/src/services/outlook/outlook.service.ts) from the 30-minute
// boyce_armory_outlook.pine reads; read straight from Firestore.

enum OutlookBias { up, down, neutral }

OutlookBias _bias(Object? v) => switch (v) {
      'up' => OutlookBias.up,
      'down' => OutlookBias.down,
      _ => OutlookBias.neutral,
    };

double? _num(Object? v) => v is num ? v.toDouble() : null;
DateTime? _time(Object? v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;

extension OutlookBiasX on OutlookBias {
  /// Options wording: stock up -> CALL, down -> PUT.
  String get side => switch (this) {
        OutlookBias.up => 'CALL',
        OutlookBias.down => 'PUT',
        OutlookBias.neutral => 'NO CALL',
      };
  String get word => switch (this) {
        OutlookBias.up => 'UP',
        OutlookBias.down => 'DOWN',
        OutlookBias.neutral => 'NEUTRAL',
      };
}

class OutlookRead {
  const OutlookRead({
    required this.bias,
    required this.score,
    required this.why,
    this.since,
    this.callPrice,
  });

  factory OutlookRead.fromMap(Object? raw) {
    final Map<String, dynamic> m =
        raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
    return OutlookRead(
      bias: _bias(m['bias']),
      score: (m['score'] as num?)?.toInt() ?? 0,
      why: (m['why'] as String?) ?? '',
      since: _time(m['since']),
      callPrice: _num(m['callPrice']),
    );
  }

  final OutlookBias bias;
  final int score;
  final String why;
  final DateTime? since;
  final double? callPrice;
}

class Tally {
  const Tally(this.hits, this.total, {this.key = '', this.baseHits = 0});
  factory Tally.fromMap(Object? raw) {
    final Map<String, dynamic> m =
        raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
    return Tally(
      (m['hits'] as num?)?.toInt() ?? 0,
      (m['total'] as num?)?.toInt() ?? 0,
      key: (m['key'] as String?) ?? '',
      baseHits: (m['baseHits'] as num?)?.toInt() ?? 0,
    );
  }
  final int hits;
  final int total;
  final String key;

  /// How many of the same reads "always UP" would have got right.
  final int baseHits;

  /// Whole-number percent, or null with nothing scored yet.
  int? get pct => total == 0 ? null : (hits * 100 / total).round();
  int? get basePct => total == 0 ? null : (baseHits * 100 / total).round();

  /// "3 of 4 (75%)", or "no calls yet".
  String get label => total == 0 ? 'no calls yet' : '$hits of $total ($pct%)';
  String get baseLabel => total == 0 ? '—' : '$baseHits of $total ($basePct%)';

  static Tally sum(List<Tally> list) => Tally(
        list.fold<int>(0, (int a, Tally t) => a + t.hits),
        list.fold<int>(0, (int a, Tally t) => a + t.total),
        baseHits: list.fold<int>(0, (int a, Tally t) => a + t.baseHits),
      );
}

/// One headline day call (the 10:00 ET read) and how it did.
class DayRecord {
  const DayRecord({
    required this.key,
    required this.call,
    required this.hit,
    required this.baseHit,
    required this.hits,
    required this.total,
  });
  factory DayRecord.fromMap(Object? raw) {
    final Map<String, dynamic> m =
        raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
    return DayRecord(
      key: (m['key'] as String?) ?? '',
      call: m['call'] == null ? null : _bias(m['call']),
      hit: m['hit'] as bool?,
      baseHit: m['baseHit'] as bool?,
      hits: (m['hits'] as num?)?.toInt() ?? 0,
      total: (m['total'] as num?)?.toInt() ?? 0,
    );
  }
  final String key;
  final OutlookBias? call;
  final bool? hit;
  final bool? baseHit;
  final int hits;
  final int total;
}

/// Latest read from one chart timeframe ("5", "15", "30").
class TfRead {
  const TfRead({required this.bias, required this.score, this.at, this.price});
  factory TfRead.fromMap(Object? raw) {
    final Map<String, dynamic> m =
        raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
    return TfRead(
      bias: _bias(m['bias']),
      score: (m['score'] as num?)?.toInt() ?? 0,
      at: _time(m['at']),
      price: _num(m['price']),
    );
  }
  final OutlookBias bias;
  final int score;
  final DateTime? at;
  final double? price;
}

class OutlookEvent {
  const OutlookEvent({required this.type, required this.level, this.at, this.price, this.tf = '30'});
  factory OutlookEvent.fromMap(Object? raw) {
    final Map<String, dynamic> m =
        raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
    return OutlookEvent(
      type: (m['type'] as String?) ?? 'none',
      level: (m['level'] as String?) ?? '',
      at: _time(m['at']),
      price: _num(m['price']),
      tf: (m['tf'] as String?) ?? '30',
    );
  }
  final String tf;
  final String type;
  final String level;
  final DateTime? at;
  final double? price;

  bool get bullish => type == 'reversal_up' || type == 'rejection_low';

  String get label => switch (type) {
        'reversal_up' => 'Reversal up',
        'reversal_down' => 'Reversal down',
        'rejection_high' => level.isEmpty ? 'Rejected high' : 'Rejected at $level',
        'rejection_low' => level.isEmpty ? 'Held low' : 'Held $level',
        _ => '',
      };
}

class OutlookAlert {
  const OutlookAlert({
    required this.id,
    required this.side,
    required this.mode,
    required this.strategy,
    required this.entry,
    required this.stop,
    required this.target,
    required this.status,
    this.at,
    this.pushed,
    this.pushReason,
    this.exitPrice,
    this.rMultiple,
    this.netRMultiple,
    this.exitReason,
    this.closedAt,
  });

  factory OutlookAlert.fromMap(String id, Object? raw) {
    final Map<String, dynamic> m =
        raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
    return OutlookAlert(
      id: (m['id'] as String?) ?? id,
      side: (m['side'] as String?) ?? '',
      mode: (m['mode'] as String?) ?? '',
      strategy: (m['strategy'] as String?) ?? '',
      entry: _num(m['entry']) ?? 0,
      stop: _num(m['stop']) ?? 0,
      target: _num(m['target']) ?? 0,
      status: (m['status'] as String?) ?? 'open',
      at: _time(m['at']),
      pushed: m['pushed'] as bool?,
      pushReason: m['pushReason'] as String?,
      exitPrice: _num(m['exitPrice']),
      rMultiple: _num(m['rMultiple']),
      netRMultiple: _num(m['netRMultiple']),
      exitReason: m['exitReason'] as String?,
      closedAt: _time(m['closedAt']),
    );
  }

  final String id;
  final String side;
  final String mode;
  final String strategy;
  final double entry;
  final double stop;
  final double target;
  final String status;
  final DateTime? at;
  /// null = push result not reported yet.
  final bool? pushed;
  final String? pushReason;
  final double? exitPrice;
  final double? rMultiple;
  final double? netRMultiple;
  final String? exitReason;
  final DateTime? closedAt;

  bool get isCall => side == 'CALL';
  bool get closed => status == 'closed';
  String get lengthLabel => mode == 'day' ? 'DAY' : 'SWING';
  String get strategyLabel => switch (strategy) {
        'trend_pullback' => 'Trend-Pullback',
        'mean_reversion' => 'Mean-Reversion',
        'double_breakout' => 'Double-Breakout',
        'opening_range' => 'Opening-Range',
        _ => strategy,
      };
}

class TickerOutlook {
  const TickerOutlook({
    required this.symbol,
    required this.rank,
    required this.day,
    required this.week,
    required this.levels,
    required this.events,
    required this.headline,
    required this.weekAccuracy,
    required this.intraday,
    required this.recentDays,
    required this.recentWeeks,
    required this.tfs,
    this.price,
    this.updatedAt,
    this.latestAlert,
    this.vix,
    this.rs,
    this.rvol,
    this.earningsDate,
    this.earningsInDays,
  });

  factory TickerOutlook.fromMap(String id, Map<String, dynamic> m) {
    Map<String, dynamic> map(Object? v) =>
        v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};
    final Map<String, dynamic> acc = map(m['accuracy']);
    final Map<String, dynamic> lv = map(m['levels']);
    final Map<String, dynamic> mk = map(m['market']);
    final Map<String, dynamic> er = map(m['earnings']);
    final Map<String, dynamic> intra = map(acc['intraday']);
    final Map<String, dynamic> tf = map(m['tfs']);
    return TickerOutlook(
      symbol: (m['symbol'] as String?) ?? id,
      rank: (m['rank'] as num?)?.toInt() ?? 999,
      price: _num(m['price']),
      updatedAt: _time(m['updatedAt']),
      day: OutlookRead.fromMap(m['day']),
      week: OutlookRead.fromMap(m['week']),
      levels: <String, double?>{
        for (final MapEntry<String, dynamic> e in lv.entries) e.key: _num(e.value),
      },
      events: m['events'] is List
          ? (m['events'] as List).map(OutlookEvent.fromMap).toList()
          : const <OutlookEvent>[],
      headline: Tally.fromMap(acc['headline']),
      weekAccuracy: Tally.fromMap(acc['week']),
      intraday: <String, Tally>{
        for (final MapEntry<String, dynamic> e in intra.entries) e.key: Tally.fromMap(e.value),
      },
      recentDays: acc['recentDays'] is List
          ? (acc['recentDays'] as List).map(DayRecord.fromMap).toList()
          : const <DayRecord>[],
      recentWeeks: acc['recentWeeks'] is List
          ? (acc['recentWeeks'] as List).map(Tally.fromMap).toList()
          : const <Tally>[],
      tfs: <String, TfRead>{
        for (final MapEntry<String, dynamic> e in tf.entries) e.key: TfRead.fromMap(e.value),
      },
      latestAlert: m['latestAlert'] is Map
          ? OutlookAlert.fromMap('', m['latestAlert'])
          : null,
      vix: _num(mk['vix']),
      rs: _num(mk['rs']),
      rvol: _num(mk['rvol']),
      earningsDate: er['date'] as String?,
      earningsInDays: (er['inDays'] as num?)?.toInt(),
    );
  }

  final String symbol;
  final int rank;
  final double? price;
  final DateTime? updatedAt;
  final OutlookRead day;
  final OutlookRead week;
  final Map<String, double?> levels;
  final List<OutlookEvent> events;

  /// The 10:00 ET day call vs the close, all time.
  final Tally headline;
  final Tally weekAccuracy;

  /// Intraday reads per timeframe ("5", "15", "30") vs price 30/60 min later.
  final Map<String, Tally> intraday;
  final List<DayRecord> recentDays;
  final List<Tally> recentWeeks;
  final Map<String, TfRead> tfs;
  final OutlookAlert? latestAlert;
  final double? vix;
  final double? rs;
  final double? rvol;
  final String? earningsDate;
  final int? earningsInDays;

  /// Headline day calls over the last 20 scored days.
  Tally get dayRecent {
    final List<DayRecord> scored =
        recentDays.where((DayRecord d) => d.hit != null).toList();
    return Tally(
      scored.where((DayRecord d) => d.hit == true).length,
      scored.length,
      baseHits: scored.where((DayRecord d) => d.baseHit == true).length,
    );
  }

  Tally get weekRecent => Tally.sum(recentWeeks);

  OutlookEvent? get lastEvent => events.isEmpty ? null : events.last;

  /// Time of the latest 30-minute read (the card's main call).
  DateTime? get mainReadAt => tfs['30']?.at ?? updatedAt;

  bool get hasRead => mainReadAt != null;

  /// Earnings within the next week.
  bool get earningsSoon => earningsInDays != null && earningsInDays! >= 0 && earningsInDays! <= 7;

  /// The 5m and 15m reads both point against the 30m day call.
  bool get weakening {
    if (day.bias == OutlookBias.neutral) return false;
    final OutlookBias against =
        day.bias == OutlookBias.up ? OutlookBias.down : OutlookBias.up;
    return tfs['5']?.bias == against && tfs['15']?.bias == against;
  }

  /// 0-4: the day call, plus each of week / 15m / 5m that agrees with it.
  int get strength {
    if (day.bias == OutlookBias.neutral) return 0;
    int s = 1;
    if (week.bias == day.bias) s++;
    if (tfs['15']?.bias == day.bias) s++;
    if (tfs['5']?.bias == day.bias) s++;
    return s;
  }
}

/// Card status from the clock and how fresh the reads are.
enum OutlookStatus { live, notUpdating, marketClosed }

/// New York time for `utc` (US daylight-saving rules).
DateTime nyTime(DateTime utc) {
  final DateTime u = utc.toUtc();
  DateTime nthSunday(int year, int month, int n) {
    DateTime d = DateTime.utc(year, month, 1);
    while (d.weekday != DateTime.sunday) {
      d = d.add(const Duration(days: 1));
    }
    return d.add(Duration(days: 7 * (n - 1)));
  }

  final DateTime dstStart = nthSunday(u.year, 3, 2).add(const Duration(hours: 7)); // 2am EST
  final DateTime dstEnd = nthSunday(u.year, 11, 1).add(const Duration(hours: 6)); // 2am EDT
  final bool dst = !u.isBefore(dstStart) && u.isBefore(dstEnd);
  return u.subtract(Duration(hours: dst ? 4 : 5));
}

bool marketOpenAt(DateTime now) {
  final DateTime ny = nyTime(now);
  if (ny.weekday == DateTime.saturday || ny.weekday == DateTime.sunday) return false;
  final int mins = ny.hour * 60 + ny.minute;
  return mins >= 9 * 60 + 30 && mins < 16 * 60;
}

const Duration kOutlookStaleAfter = Duration(minutes: 45);

/// NOT UPDATING only when the market is open and other tickers are still
/// getting reads; if none are, the market is closed (or a holiday).
OutlookStatus outlookStatus(TickerOutlook o, List<TickerOutlook> all, DateTime now) {
  if (!marketOpenAt(now)) return OutlookStatus.marketClosed;
  bool fresh(TickerOutlook x) =>
      x.mainReadAt != null && now.difference(x.mainReadAt!) <= kOutlookStaleAfter;
  // Allow the first read of the day to land (it arrives at 10:00 ET).
  final DateTime ny = nyTime(now);
  final bool firstReadPending = ny.hour * 60 + ny.minute < 10 * 60 + 15;
  if (firstReadPending) return OutlookStatus.marketClosed;
  if (!all.any(fresh)) return OutlookStatus.marketClosed;
  return fresh(o) ? OutlookStatus.live : OutlookStatus.notUpdating;
}
