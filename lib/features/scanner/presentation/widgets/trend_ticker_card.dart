import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/models/ticker_outlook_model.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/card_background.dart';
import '../../../../shared/widgets/ticker_logo.dart';
import '../providers/live_price_provider.dart';
import '../providers/outlook_providers.dart';
import 'call_extras.dart';
import 'outlook_card.dart' show StatusBadge;
import 'watchlist_star.dart';

/// Which half of the scanner a card belongs to.
enum TrendMode { day, swing }

extension TrendModeX on TrendMode {
  /// Direction-call engines that feed this mode.
  Set<String> get engines => switch (this) {
        TrendMode.day => const <String>{'dayvol'},
        TrendMode.swing => const <String>{'dip', 'squeeze'},
      };
  String get trendLabel => this == TrendMode.day ? 'DAY TREND' : 'WEEK TREND';
}

/// The direction call to show for a mode: the newest open call, else the newest graded one.
DirectionCall? directionCallFor(TickerOutlook o, TrendMode mode) {
  final List<DirectionCall> list = o.directionLatest.values
      .where((DirectionCall c) => mode.engines.contains(c.engine))
      .toList()
    ..sort((DirectionCall a, DirectionCall b) =>
        (b.at ?? DateTime(2000)).compareTo(a.at ?? DateTime(2000)));
  for (final DirectionCall c in list) {
    if (c.isOpen) return c;
  }
  return list.isEmpty ? null : list.first;
}

/// Graded direction calls for a mode, summed across its engines and both directions.
DirectionTally directionTallyFor(TickerOutlook o, TrendMode mode) {
  int calls = 0, hit = 0, miss = 0, flat = 0;
  o.directionStats.forEach((String key, DirectionTally t) {
    if (mode.engines.contains(key.split('_').first)) {
      calls += t.calls;
      hit += t.hit;
      miss += t.miss;
      flat += t.flat;
    }
  });
  return DirectionTally(calls: calls, hit: hit, miss: miss, flat: flat);
}

/// The card's overall lean: an open direction call wins, else the steadied
/// trend (flips only after two 30-minute reads in a row), else the raw read.
OutlookBias trendBiasFor(TickerOutlook o, TrendMode mode) {
  final DirectionCall? c = directionCallFor(o, mode);
  if (c != null && c.isOpen) return c.dir;
  if (!o.hasRead) return OutlookBias.neutral;
  final ArtRead? art = mode == TrendMode.day ? o.artDay : o.artWeek;
  if (art != null) return art.bias;
  return mode == TrendMode.day ? o.day.bias : o.week.bias;
}

/// Dec 18 2026: permanent per-ticker card on the Scanner tab, built on the
/// same full-bleed art as the old alert cards. The art follows the trend:
/// green bull when UP, red bear when DOWN, plain dark when there is no trend
/// yet. All text sits on the right half so the artwork stays dominant.
/// Stock direction only; no options wording.
class TrendTickerCard extends StatelessWidget {
  const TrendTickerCard({
    super.key,
    required this.outlook,
    required this.mode,
    required this.status,
  });

  final TickerOutlook outlook;
  final TrendMode mode;
  final OutlookStatus status;

  @override
  Widget build(BuildContext context) {
    final TickerOutlook o = outlook;
    final OutlookBias bias = trendBiasFor(o, mode);
    final bool down = status == OutlookStatus.notUpdating;
    final CardArt art = switch (bias) {
      OutlookBias.up => CardArt.bullCall,
      OutlookBias.down => CardArt.bearPut,
      OutlookBias.neutral => CardArt.none,
    };
    final Color accent = down
        ? AppColors.bearish
        : switch (bias) {
            OutlookBias.up => AppColors.bullish,
            OutlookBias.down => AppColors.bearish,
            OutlookBias.neutral => AppColors.gold,
          };
    final DirectionCall? call = directionCallFor(o, mode);

    return CardBackground(
      art: art,
      accentColor: accent,
      glow: call != null && call.isOpen,
      minHeight: 240,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      onTap: () => context.push(RoutePaths.outlookDetailFor(o.symbol)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Align(
            alignment: Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.56,
              child: _RightColumn(outlook: o, mode: mode, bias: bias, call: call, status: status),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              _ChartButton(symbol: o.symbol),
              const Spacer(),
              WatchlistStar(symbol: o.symbol),
            ],
          ),
          const SizedBox(height: 6),
          _Footer(outlook: o, mode: mode),
        ],
      ),
    );
  }
}

class _RightColumn extends ConsumerWidget {
  const _RightColumn({
    required this.outlook,
    required this.mode,
    required this.bias,
    required this.call,
    required this.status,
  });
  final TickerOutlook outlook;
  final TrendMode mode;
  final OutlookBias bias;
  final DirectionCall? call;
  final OutlookStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TickerOutlook o = outlook;
    final OutlookRead read = mode == TrendMode.day ? o.day : o.week;
    final LiveQuote? q = ref.watch(liveQuoteProvider(o.symbol)).asData?.value;
    final DateTime now = ref.watch(outlookClockProvider).asData?.value ?? DateTime.now();
    final LiveLevels? live = (o.live != null && o.live!.freshAt(now)) ? o.live : null;
    final double? prev = o.levels['prevClose'];
    final double? price = live?.price ?? q?.price ?? o.price;
    final ArtRead? art = mode == TrendMode.day ? o.artDay : o.artWeek;
    final double? pct = q?.changePct ??
        ((o.price != null && prev != null && prev > 0) ? (o.price! / prev - 1) * 100 : null);
    final DirectionCall? c = call;
    final DirectionTally tally = directionTallyFor(o, mode);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        StatusBadge(status: status),
        if (status == OutlookStatus.notUpdating) ...<Widget>[
          const SizedBox(height: 4),
          const _Shadowed(
            'Not getting data. Do not trade from this card.',
            textAlign: TextAlign.right,
            style: TextStyle(color: AppColors.bearish, fontSize: 11, fontWeight: FontWeight.w800),
          ),
        ],
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            Flexible(
              child: _Shadowed(
                o.symbol,
                style: AppTypography.mono(size: 26, weight: FontWeight.w800, color: Colors.white),
              ),
            ),
            const SizedBox(width: 8),
            TickerLogo(symbol: o.symbol, size: 34, borderRadius: 10),
          ],
        ),
        const SizedBox(height: 8),
        _TrendPill(bias: bias),
        const SizedBox(height: 10),
        _Line(
          label: mode.trendLabel,
          value: o.hasRead ? read.bias.word : '—',
          color: o.hasRead ? _biasColor(read.bias) : Colors.white70,
        ),
        const SizedBox(height: 4),
        _Line(
          label: 'CALL',
          value: c == null ? 'none yet' : '${c.dir.word} · ${c.windowShort}',
          color: c == null ? Colors.white70 : _biasColor(c.dir),
        ),
        if (c != null) ...<Widget>[
          const SizedBox(height: 4),
          _Line(
            label: c.isOpen ? 'FROM' : 'RESULT',
            value: c.isOpen
                ? (c.price == null ? 'open' : '${Formatters.price(c.price)} · open')
                : '${c.resultWord} ${c.moveLabel}'.trim(),
            color: c.isOpen
                ? AppColors.gold
                : switch (c.result) {
                    'hit' => AppColors.bullish,
                    'miss' => AppColors.bearish,
                    _ => Colors.white70,
                  },
          ),
        ],
        if (c != null && c.isOpen) ...<Widget>[
          const SizedBox(height: 6),
          CallProgressBar(call: c, price: price, now: now),
        ],
        const SizedBox(height: 4),
        _Line(label: 'PRICE', value: price == null ? '—' : Formatters.price(price)),
        const SizedBox(height: 4),
        _Line(
          label: '%',
          value: pct == null ? '—' : '${pct >= 0 ? '+' : ''}${pct.toStringAsFixed(2)}%',
          color: pct == null ? Colors.white : (pct >= 0 ? AppColors.bullish : AppColors.bearish),
        ),
        if (live != null && live.spark.length >= 2 && mode == TrendMode.day) ...<Widget>[
          const SizedBox(height: 6),
          PriceSparkline(values: live.spark, reference: (c != null && c.isOpen) ? c.price : null, height: 28),
        ],
        if (c == null || !c.isOpen)
          if (art?.flipAt != null && art!.bias != OutlookBias.neutral) ...<Widget>[
            const SizedBox(height: 4),
            _Shadowed(
              'Trend ${art.bias.word} since ${_since(art.flipAt!, now)}',
              textAlign: TextAlign.right,
              style: const TextStyle(color: Color(0xFFB6BBC4), fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ],
        const SizedBox(height: 8),
        CardChips(outlook: o, call: c, now: now),
        const SizedBox(height: 6),
        _Shadowed(
          tally.calls == 0 ? 'No graded calls yet' : 'Calls hit ${tally.label}',
          textAlign: TextAlign.right,
          style: const TextStyle(color: Color(0xFFB6BBC4), fontSize: 11, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

/// "10:30 AM" today, else "Tue 2:00 PM".
String _since(DateTime t, DateTime now) {
  final DateTime l = t.toLocal();
  final int h = l.hour % 12 == 0 ? 12 : l.hour % 12;
  final String hm = '$h:${l.minute.toString().padLeft(2, '0')} ${l.hour < 12 ? 'AM' : 'PM'}';
  final bool today = l.year == now.year && l.month == now.month && l.day == now.day;
  if (today) return hm;
  const List<String> days = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  return '${days[l.weekday - 1]} $hm';
}

Color _biasColor(OutlookBias b) => switch (b) {
      OutlookBias.up => AppColors.bullish,
      OutlookBias.down => AppColors.bearish,
      OutlookBias.neutral => Colors.white70,
    };

class _TrendPill extends StatelessWidget {
  const _TrendPill({required this.bias});
  final OutlookBias bias;

  @override
  Widget build(BuildContext context) {
    final Color color = bias == OutlookBias.neutral ? AppColors.textSecondary : _biasColor(bias);
    final IconData icon = switch (bias) {
      OutlookBias.up => Icons.trending_up,
      OutlookBias.down => Icons.trending_down,
      OutlookBias.neutral => Icons.trending_flat,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, color: color, size: 13),
          const SizedBox(width: 5),
          Text(
            bias == OutlookBias.neutral ? 'NO TREND' : bias.word,
            style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.8),
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value, this.color});
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: <Widget>[
        _Shadowed(
          label,
          style: const TextStyle(
            color: AppColors.textTertiary,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: _Shadowed(
            value,
            textAlign: TextAlign.right,
            style: AppTypography.mono(size: 14, weight: FontWeight.w700, color: color ?? Colors.white),
          ),
        ),
      ],
    );
  }
}

class _ChartButton extends StatelessWidget {
  const _ChartButton({required this.symbol});
  final String symbol;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push('/chart/$symbol'),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.show_chart, size: 14, color: Colors.white70),
            SizedBox(width: 6),
            Text(
              'CHART',
              style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.0),
            ),
          ],
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.outlook, required this.mode});
  final TickerOutlook outlook;
  final TrendMode mode;

  @override
  Widget build(BuildContext context) {
    final DateTime? at = outlook.mainReadAt;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: <Widget>[
        _Shadowed(
          at == null ? 'waiting for the first read' : 'updated ${Formatters.timeAgo(at)}',
          style: const TextStyle(color: AppColors.textTertiary, fontSize: 11, fontWeight: FontWeight.w600),
        ),
        const SizedBox(width: 10),
        const _Shadowed(
          'Details',
          style: TextStyle(color: AppColors.gold, fontSize: 11, fontWeight: FontWeight.w800),
        ),
        const Icon(Icons.chevron_right, color: AppColors.gold, size: 16),
      ],
    );
  }
}

/// Text that lifts off the artwork with a soft shadow (same as the alert cards).
class _Shadowed extends StatelessWidget {
  const _Shadowed(this.text, {required this.style, this.textAlign});
  final String text;
  final TextStyle style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      style: style.copyWith(
        shadows: const <Shadow>[Shadow(color: Color(0xAA000000), offset: Offset(0, 1), blurRadius: 4)],
      ),
    );
  }
}
