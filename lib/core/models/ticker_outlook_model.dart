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
    this.directionLatest = const <String, DirectionCall>{},
    this.directionStats = const <String, DirectionTally>{},
    this.live,
    this.artDay,
    this.artWeek,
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
      directionLatest: _directionLatest(m),
      directionStats: <String, DirectionTally>{
        for (final MapEntry<String, dynamic> e in map(m['directionStats']).entries)
          e.key: DirectionTally.fromMap(e.value),
      },
      live: m['live'] is Map ? LiveLevels.fromMap(map(m['live'])) : null,
      artDay: map(m['art'])['day'] is Map ? ArtRead.fromMap(map(map(m['art'])['day'])) : null,
      artWeek: map(m['art'])['week'] is Map ? ArtRead.fromMap(map(map(m['art'])['week'])) : null,
    );
  }

  /// Latest call per engine. Older docs only have `latestDirection`.
  static Map<String, DirectionCall> _directionLatest(Map<String, dynamic> m) {
    final Map<String, DirectionCall> out = <String, DirectionCall>{};
    if (m['directionLatest'] is Map) {
      (m['directionLatest'] as Map).forEach((Object? k, Object? v) {
        if (v is Map) out[k.toString()] = DirectionCall.fromMap(v);
      });
    }
    if (out.isEmpty && m['latestDirection'] is Map) {
      final DirectionCall c = DirectionCall.fromMap(m['latestDirection'] as Map);
      out[c.engine] = c;
    }
    return out;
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

  /// Latest direction call per engine ("dip", "squeeze", "dayvol").
  final Map<String, DirectionCall> directionLatest;

  /// Graded direction calls per "engine_DIR" key, plus "all".
  final Map<String, DirectionTally> directionStats;

  /// 1-minute Pulse levels (Dec 19 2026), refreshed every 3 minutes in market hours.
  final LiveLevels? live;

  /// Steadier card art: flips only after two 30-minute reads in a row.
  final ArtRead? artDay;
  final ArtRead? artWeek;

  /// The call to show on the card: the newest open call, else the newest graded one.
  DirectionCall? get currentDirection {
    if (directionLatest.isEmpty) return null;
    final List<DirectionCall> list = directionLatest.values.toList()
      ..sort((DirectionCall a, DirectionCall b) =>
          (b.at ?? DateTime(2000)).compareTo(a.at ?? DateTime(2000)));
    for (final DirectionCall c in list) {
      if (c.isOpen) return c;
    }
    return list.first;
  }

  DirectionTally get directionAll => directionStats['all'] ?? const DirectionTally();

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

/// NYSE full closures and 1:00 PM ET early closes (nyse.com hours calendar).
/// Same list as backend/src/utils/market-calendar.ts; extend each December.
const Set<String> kNyseHolidays = <String>{
  '2026-01-01', '2026-01-19', '2026-02-16', '2026-04-03', '2026-05-25',
  '2026-06-19', '2026-07-03', '2026-09-07', '2026-11-26', '2026-12-25',
  '2027-01-01', '2027-01-18', '2027-02-15', '2027-03-26', '2027-05-31',
  '2027-06-18', '2027-07-05', '2027-09-06', '2027-11-25', '2027-12-24',
  '2028-01-17', '2028-02-21', '2028-04-14', '2028-05-29', '2028-06-19',
  '2028-07-04', '2028-09-04', '2028-11-23', '2028-12-25',
};
const Set<String> kNyseEarlyCloses = <String>{'2026-11-27', '2026-12-24', '2027-11-26', '2028-07-03', '2028-11-24'};

String _ymd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// A weekday that is not an NYSE holiday (date read as a New York date).
bool isTradingDayNy(DateTime ny) =>
    ny.weekday != DateTime.saturday && ny.weekday != DateTime.sunday && !kNyseHolidays.contains(_ymd(ny));

/// Close in minutes after midnight New York time: 960, or 780 on early-close days.
int closeMinuteNy(DateTime ny) => kNyseEarlyCloses.contains(_ymd(ny)) ? 13 * 60 : 16 * 60;

bool marketOpenAt(DateTime now) {
  final DateTime ny = nyTime(now);
  if (!isTradingDayNy(ny)) return false;
  final int mins = ny.hour * 60 + ny.minute;
  return mins >= 9 * 60 + 30 && mins < closeMinuteNy(ny);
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


// Dec 18 2026: direction calls (boyce_armory_direction.pine). Stock only:
// UP or DOWN over a stated window, graded by the script itself.
// Backend: backend/src/services/direction/direction.service.ts.

const Map<String, String> kDirectionEngineLabels = <String, String>{
  'dip': 'Dip in an uptrend',
  'squeeze': 'Squeeze breakout',
  'dayvol': 'Big opening volume',
};

/// How often always calling UP / DOWN hit over the same window in the
/// backtests. A call type only has an edge if it beats this.
const Map<String, double> kDirectionBaseline = <String, double>{
  'dip_UP': 0.49,
  'dip_DOWN': 0.35,
  'squeeze_UP': 0.49,
  'squeeze_DOWN': 0.35,
  'dayvol_UP': 0.42,
  'dayvol_DOWN': 0.39,
};

class DirectionCall {
  const DirectionCall({
    required this.id,
    required this.engine,
    required this.dir,
    required this.horizon,
    this.price,
    this.atr,
    this.why = '',
    this.at,
    this.open = true,
    this.result,
    this.exit,
    this.movePct,
  });

  factory DirectionCall.fromMap(Map<dynamic, dynamic> raw) {
    final Map<String, dynamic> m = Map<String, dynamic>.from(raw);
    return DirectionCall(
      id: (m['id'] as String?) ?? '',
      engine: (m['engine'] as String?) ?? '',
      dir: m['dir'] == 'DOWN' ? OutlookBias.down : OutlookBias.up,
      horizon: (m['horizon'] as String?) ?? '',
      price: _num(m['price']),
      atr: _num(m['atr']),
      why: (m['why'] as String?) ?? '',
      at: _time(m['at']),
      open: m['status'] != 'graded',
      result: m['result'] as String?,
      exit: _num(m['exit']),
      movePct: _num(m['movePct']),
    );
  }

  final String id;
  final String engine;
  final OutlookBias dir;

  /// "day" or "<n>d" (trading days).
  final String horizon;
  final double? price;

  /// Daily ATR at the call (sent from Dec 19 2026; null on older calls).
  final double? atr;
  final String why;
  final DateTime? at;
  final bool open;

  /// Price where the call is graded a miss: 0.1 x ATR the wrong way for a
  /// day call, 0.5 x ATR for a swing call. Null when price or ATR is missing.
  double? get wrongPrice {
    if (price == null || atr == null || atr! <= 0) return null;
    final double k = isDay ? 0.1 : 0.5;
    return dir == OutlookBias.up ? price! - k * atr! : price! + k * atr!;
  }

  /// "hit", "miss" or "flat" once graded.
  final String? result;
  final double? exit;
  final double? movePct;

  bool get isOpen => open;
  bool get isDay => horizon == 'day';
  String get engineLabel => kDirectionEngineLabels[engine] ?? engine;

  /// "by today's close" or "next 10 trading days".
  String get windowLabel {
    if (isDay) return "by today's close";
    final int? n = int.tryParse(horizon.replaceAll('d', ''));
    return n == null ? horizon : 'next $n trading days';
  }

  /// Short form for the card: "today" or "10 days".
  String get windowShort {
    if (isDay) return 'today';
    final int? n = int.tryParse(horizon.replaceAll('d', ''));
    return n == null ? horizon : '$n days';
  }

  String get resultWord => switch (result) {
        'hit' => 'Hit',
        'miss' => 'Miss',
        'flat' => 'Flat',
        _ => 'Open',
      };

  /// "+2.1%" (the stock's own move, not adjusted for the call side).
  String get moveLabel {
    final double? v = movePct;
    if (v == null) return '';
    return '${v >= 0 ? '+' : ''}${v.toStringAsFixed(1)}%';
  }
}

class DirectionTally {
  const DirectionTally({
    this.calls = 0,
    this.hit = 0,
    this.miss = 0,
    this.flat = 0,
    this.barrierHit = 0,
    this.barrierMiss = 0,
  });

  factory DirectionTally.fromMap(Object? raw) {
    final Map<String, dynamic> m =
        raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
    int i(String k) => (m[k] as num?)?.toInt() ?? 0;
    return DirectionTally(
      calls: i('calls'),
      hit: i('hit'),
      miss: i('miss'),
      flat: i('flat'),
      barrierHit: i('barrierHit'),
      barrierMiss: i('barrierMiss'),
    );
  }

  final int calls;
  final int hit;
  final int miss;
  final int flat;
  final int barrierHit;
  final int barrierMiss;

  int? get pct => calls == 0 ? null : (hit * 100 / calls).round();

  /// "6 of 10 (60%)", or "no calls yet".
  String get label => calls == 0 ? 'no calls yet' : '$hit of $calls ($pct%)';
}


/// Dec 19 2026: live levels from the 1-minute Pulse feed
/// (backend/src/services/pulse/pulse.service.ts, `ticker_outlooks.live`).
class LiveLevels {
  const LiveLevels({
    this.price,
    this.barAt,
    this.dayOpen,
    this.dayHigh,
    this.dayLow,
    this.vwap,
    this.orHigh,
    this.orLow,
    this.pdh,
    this.pdl,
    this.pdc,
    this.rvol,
    this.tf = const <String, int?>{},
    this.earnDays,
    this.spark = const <double>[],
    this.updatedAt,
  });

  factory LiveLevels.fromMap(Map<String, dynamic> m) {
    final Map<String, dynamic> tf =
        m['tf'] is Map ? Map<String, dynamic>.from(m['tf'] as Map) : <String, dynamic>{};
    return LiveLevels(
      price: _num(m['price']),
      barAt: _time(m['barAt']),
      dayOpen: _num(m['dayOpen']),
      dayHigh: _num(m['dayHigh']),
      dayLow: _num(m['dayLow']),
      vwap: _num(m['vwap']),
      orHigh: _num(m['orHigh']),
      orLow: _num(m['orLow']),
      pdh: _num(m['pdh']),
      pdl: _num(m['pdl']),
      pdc: _num(m['pdc']),
      rvol: _num(m['rvol']),
      tf: <String, int?>{for (final MapEntry<String, dynamic> e in tf.entries) e.key: (e.value as num?)?.toInt()},
      earnDays: (m['earnDays'] as num?)?.toInt(),
      spark: m['spark'] is List
          ? (m['spark'] as List).whereType<num>().map((num n) => n.toDouble()).toList()
          : const <double>[],
      updatedAt: _time(m['updatedAt']),
    );
  }

  final double? price;
  final DateTime? barAt;
  final double? dayOpen;
  final double? dayHigh;
  final double? dayLow;
  final double? vwap;
  final double? orHigh;
  final double? orLow;
  final double? pdh;
  final double? pdl;
  final double? pdc;

  /// Volume vs the same time of day over the last 10 sessions (1.0 = normal).
  final double? rvol;

  /// Close vs EMA20 on the 5/15/30-minute bars: 1 above, -1 below.
  final Map<String, int?> tf;
  final int? earnDays;

  /// Today's 5-minute closes, oldest first.
  final List<double> spark;
  final DateTime? updatedAt;

  /// Written in the last 10 minutes.
  bool freshAt(DateTime now) => updatedAt != null && now.difference(updatedAt!) <= const Duration(minutes: 10);
}

/// The card art's settled direction and when it last flipped.
class ArtRead {
  const ArtRead({required this.bias, this.flipAt, this.pending});
  factory ArtRead.fromMap(Map<String, dynamic> m) => ArtRead(
        bias: _bias(m['bias']),
        flipAt: _time(m['flipAt']),
        pending: m['pending'] == null ? null : _bias(m['pending']),
      );
  final OutlookBias bias;
  final DateTime? flipAt;
  final OutlookBias? pending;
}

/// Close of the call's window: the close (4 PM ET, 1 PM on early-close days)
/// the day of a day call, or after N trading days (weekends and NYSE holidays skipped).
DateTime? callDeadline(DirectionCall c) {
  final DateTime? at = c.at;
  if (at == null) return null;
  final DateTime ny = nyTime(at);
  final Duration offset = at.toUtc().difference(ny); // 4h or 5h
  DateTime d = DateTime.utc(ny.year, ny.month, ny.day);
  if (!c.isDay) {
    int left = int.tryParse(c.horizon.replaceAll('d', '')) ?? 10;
    while (left > 0) {
      d = d.add(const Duration(days: 1));
      if (isTradingDayNy(d)) left--;
    }
  }
  final DateTime close = d.add(Duration(minutes: closeMinuteNy(d)));
  // The window can cross a daylight-saving change; re-derive the offset there.
  final Duration endOffset = close.add(offset).difference(nyTime(close.add(offset)));
  return close.add(endOffset).toLocal();
}

/// Price where the call counts as a hit: the same k x ATR as the miss line,
/// the called way. Null when price or ATR is missing.
double? callHitPrice(DirectionCall c) {
  if (c.price == null || c.atr == null || c.atr! <= 0) return null;
  final double k = c.isDay ? 0.1 : 0.5;
  return c.dir == OutlookBias.up ? c.price! + k * c.atr! : c.price! - k * c.atr!;
}

/// 0 at the wrong-if line, 0.5 at the call price, 1 at the hit line.
double? callProgress(DirectionCall c, double? price) {
  final double? w = c.wrongPrice, h = callHitPrice(c);
  if (w == null || h == null || price == null || h == w) return null;
  return ((price - w) / (h - w)).clamp(0.0, 1.0);
}
