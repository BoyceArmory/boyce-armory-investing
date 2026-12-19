import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/macro_calendar.dart';
import '../../../../core/models/ticker_outlook_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../providers/outlook_providers.dart';

// Dec 19 2026: card pieces built on the 1-minute Pulse feed and the call
// fields: progress toward hit / wrong-if, time left, event chips, Day/Swing
// agreement, the rule's record across all tickers, and a small price line.

/// Graded calls per rule ("dip_UP", "squeeze_DOWN", ...), summed over every ticker.
final Provider<Map<String, DirectionTally>> ruleStatsProvider =
    Provider<Map<String, DirectionTally>>((Ref ref) {
  final List<TickerOutlook> all = ref.watch(tickerOutlooksProvider).asData?.value ?? const <TickerOutlook>[];
  final Map<String, List<int>> sum = <String, List<int>>{};
  for (final TickerOutlook o in all) {
    o.directionStats.forEach((String k, DirectionTally t) {
      if (!k.contains('_')) return;
      final List<int> s = sum.putIfAbsent(k, () => <int>[0, 0, 0, 0]);
      s[0] += t.calls;
      s[1] += t.hit;
      s[2] += t.miss;
      s[3] += t.flat;
    });
  }
  return <String, DirectionTally>{
    for (final MapEntry<String, List<int>> e in sum.entries)
      e.key: DirectionTally(calls: e.value[0], hit: e.value[1], miss: e.value[2], flat: e.value[3]),
  };
});

const int kRuleVerdictCalls = 30;

/// "3h 20m left", "6 trading days left", or "window closed".
String callTimeLeft(DirectionCall c, DateTime now) {
  final DateTime? end = callDeadline(c);
  if (end == null) return '';
  if (!now.isBefore(end)) return 'grading at the close';
  if (c.isDay) {
    final Duration d = end.difference(now);
    final int h = d.inHours, m = d.inMinutes % 60;
    return h > 0 ? '${h}h ${m}m left' : '${m}m left';
  }
  int days = 0;
  DateTime d = DateTime(now.year, now.month, now.day);
  final DateTime last = DateTime(end.year, end.month, end.day);
  while (d.isBefore(last)) {
    d = d.add(const Duration(days: 1));
    if (d.weekday != DateTime.saturday && d.weekday != DateTime.sunday) days++;
  }
  return days <= 0 ? 'last day' : '$days trading day${days == 1 ? '' : 's'} left';
}

/// Thin bar from the wrong-if price (left) to the hit line (right) with the
/// price marked, plus the time left. Hidden when the call has no ATR.
class CallProgressBar extends StatelessWidget {
  const CallProgressBar({super.key, required this.call, required this.price, required this.now, this.compact = true});
  final DirectionCall call;
  final double? price;
  final DateTime now;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final double? p = callProgress(call, price);
    final double? w = call.wrongPrice, h = callHitPrice(call);
    if (p == null || w == null || h == null) {
      final String left = callTimeLeft(call, now);
      return left.isEmpty ? const SizedBox.shrink() : _Small(left, align: TextAlign.right);
    }
    final Color mark = p >= 0.5 ? AppColors.bullish : AppColors.bearish;
    final TextStyle lab = TextStyle(
      color: const Color(0xFFB6BBC4),
      fontSize: compact ? 10 : 11,
      fontWeight: FontWeight.w700,
      shadows: _shadow,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        LayoutBuilder(
          builder: (BuildContext _, BoxConstraints box) => SizedBox(
            height: 12,
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Positioned(
                  left: 0,
                  right: 0,
                  top: 4,
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      gradient: LinearGradient(colors: <Color>[
                        AppColors.bearish.withValues(alpha: 0.8),
                        Colors.white24,
                        AppColors.bullish.withValues(alpha: 0.8),
                      ]),
                    ),
                  ),
                ),
                Positioned(
                  left: box.maxWidth / 2 - 1,
                  top: 1,
                  child: Container(width: 2, height: 10, color: Colors.white38),
                ),
                Positioned(
                  left: (box.maxWidth * p - 6).clamp(0.0, box.maxWidth - 12),
                  top: 0,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: mark,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 3),
        Row(
          children: <Widget>[
            Text('Wrong ${Formatters.price(w)}', style: lab),
            const Spacer(),
            Text('Hit ${Formatters.price(h)}', style: lab),
          ],
        ),
        const SizedBox(height: 2),
        _Small(callTimeLeft(call, now), align: TextAlign.right),
      ],
    );
  }
}

/// Small chips: earnings / Fed / CPI soon, Day and Swing agreeing or split,
/// and the rule's record across all tickers.
class CardChips extends ConsumerWidget {
  const CardChips({super.key, required this.outlook, required this.call, required this.now, this.alignEnd = true});
  final TickerOutlook outlook;
  final DirectionCall? call;
  final DateTime now;
  final bool alignEnd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<Widget> chips = <Widget>[];
    final TickerOutlook o = outlook;

    final int? earn = o.live?.earnDays ?? o.earningsInDays;
    if (earn != null && earn >= 0 && earn <= 5) {
      chips.add(_Chip(
        icon: Icons.event,
        text: earn == 0 ? 'Earnings today' : (earn == 1 ? 'Earnings tomorrow' : 'Earnings in $earn days'),
        color: AppColors.gold,
      ));
    }
    for (final ({MacroEvent event, int inDays}) e in macroEventsAhead(nyTime(now), days: 1)) {
      final String name = e.event.kind == 'fed' ? 'Fed' : 'CPI';
      chips.add(_Chip(
        icon: e.event.kind == 'fed' ? Icons.account_balance : Icons.receipt_long,
        text: e.inDays == 0 ? '$name today' : '$name tomorrow',
        color: AppColors.gold,
      ));
    }

    if (o.hasRead && o.day.bias != OutlookBias.neutral && o.week.bias != OutlookBias.neutral) {
      final bool agree = o.day.bias == o.week.bias;
      chips.add(_Chip(
        icon: agree ? Icons.done_all : Icons.call_split,
        text: agree ? 'Day + week agree' : 'Day vs week split',
        color: agree ? AppColors.bullish : AppColors.textSecondary,
      ));
    }

    final DirectionCall? c = call;
    if (c != null && c.isOpen && c.engine.isNotEmpty) {
      final String key = '${c.engine}_${c.dir == OutlookBias.down ? 'DOWN' : 'UP'}';
      final DirectionTally t = ref.watch(ruleStatsProvider)[key] ?? const DirectionTally();
      final double? base = kDirectionBaseline[key];
      if (t.calls < kRuleVerdictCalls) {
        chips.add(_Chip(icon: Icons.hourglass_bottom, text: 'Rule: ${t.calls} of $kRuleVerdictCalls graded', color: AppColors.textSecondary));
      } else {
        final int pct = (t.hit * 100 / t.calls).round();
        final bool beat = base != null && pct > base * 100;
        chips.add(_Chip(
          icon: beat ? Icons.verified : Icons.info_outline,
          text: base == null ? 'Rule hits $pct%' : 'Rule hits $pct% vs ${(base * 100).round()}%',
          color: beat ? AppColors.bullish : AppColors.textSecondary,
        ));
      }
    }

    if (chips.isEmpty) return const SizedBox.shrink();
    return Wrap(
      alignment: alignEnd ? WrapAlignment.end : WrapAlignment.start,
      spacing: 5,
      runSpacing: 5,
      children: chips,
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.text, required this.color});
  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

/// Today's 5-minute closes as a small line, with an optional dashed line at
/// the price the call was made from.
class PriceSparkline extends StatelessWidget {
  const PriceSparkline({super.key, required this.values, this.reference, this.height = 34, this.color});
  final List<double> values;
  final double? reference;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    if (values.length < 2) return SizedBox(height: height);
    final Color c = color ?? (values.last >= values.first ? AppColors.bullish : AppColors.bearish);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _SparkPainter(values, reference, c)),
    );
  }
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.v, this.ref, this.color);
  final List<double> v;
  final double? ref;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    double lo = v.reduce((double a, double b) => a < b ? a : b);
    double hi = v.reduce((double a, double b) => a > b ? a : b);
    final double? r = ref;
    if (r != null && (r - lo).abs() < (hi - lo) * 2 + 1e-9) {
      if (r < lo) lo = r;
      if (r > hi) hi = r;
    }
    if (hi - lo < 1e-9) {
      hi += 0.5;
      lo -= 0.5;
    }
    double y(double p) => size.height - 2 - (p - lo) / (hi - lo) * (size.height - 4);
    final double dx = size.width / (v.length - 1);

    if (r != null && r >= lo && r <= hi) {
      final Paint dash = Paint()
        ..color = AppColors.gold.withValues(alpha: 0.8)
        ..strokeWidth = 1;
      for (double x = 0; x < size.width; x += 6) {
        canvas.drawLine(Offset(x, y(r)), Offset(x + 3, y(r)), dash);
      }
    }
    final Path line = Path()..moveTo(0, y(v.first));
    for (int i = 1; i < v.length; i++) {
      line.lineTo(i * dx, y(v[i]));
    }
    final Path fill = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[color.withValues(alpha: 0.28), color.withValues(alpha: 0)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..strokeWidth = 1.6
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(Offset(size.width, y(v.last)), 2.5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SparkPainter old) => old.v != v || old.ref != ref || old.color != color;
}

/// Ticker page panel: today's levels from the 1-minute feed.
class LiveLevelsPanel extends StatelessWidget {
  const LiveLevelsPanel({super.key, required this.live, required this.now, this.callPrice});
  final LiveLevels live;
  final DateTime now;
  final double? callPrice;

  @override
  Widget build(BuildContext context) {
    final LiveLevels l = live;
    String tfWord(int? s) => s == null ? '—' : (s > 0 ? 'above' : 'below');
    final List<(String, double?)> levels = <(String, double?)>[
      ('VWAP', l.vwap),
      ('Day high', l.dayHigh),
      ('Day low', l.dayLow),
      ('Open', l.dayOpen),
      ('First 30m high', l.orHigh),
      ('First 30m low', l.orLow),
      ('Yesterday high', l.pdh),
      ('Yesterday low', l.pdl),
      ('Yesterday close', l.pdc),
    ];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.graphite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.steel),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Text(
                'TODAY, MINUTE BY MINUTE',
                style: TextStyle(color: AppColors.gold, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1),
              ),
              const Spacer(),
              Text(
                l.updatedAt == null ? '' : 'updated ${Formatters.timeAgo(l.updatedAt!)}',
                style: const TextStyle(color: AppColors.textTertiary, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 10),
          PriceSparkline(values: l.spark, reference: callPrice, height: 56),
          if (callPrice != null && l.spark.length >= 2)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text('Dashed line: the price the open call was made from.',
                  style: TextStyle(color: AppColors.textTertiary, fontSize: 11)),
            ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 8,
            children: <Widget>[
              for (final (String, double?) lv in levels)
                if (lv.$2 != null)
                  SizedBox(
                    width: 128,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(lv.$1, style: const TextStyle(color: AppColors.textTertiary, fontSize: 11)),
                        Text(Formatters.price(lv.$2), style: AppTypography.mono(size: 14, weight: FontWeight.w700)),
                      ],
                    ),
                  ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Volume vs normal for this time: ${l.rvol == null ? '—' : '${l.rvol!.toStringAsFixed(1)}x'}',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            'Price vs its 20-bar average: 5m ${tfWord(l.tf['m5'])} · 15m ${tfWord(l.tf['m15'])} · 30m ${tfWord(l.tf['m30'])}',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

const List<Shadow> _shadow = <Shadow>[Shadow(color: Color(0xAA000000), offset: Offset(0, 1), blurRadius: 4)];

class _Small extends StatelessWidget {
  const _Small(this.text, {this.align});
  final String text;
  final TextAlign? align;

  @override
  Widget build(BuildContext context) => Text(
        text,
        textAlign: align,
        style: const TextStyle(color: Color(0xFFB6BBC4), fontSize: 10, fontWeight: FontWeight.w700, shadows: _shadow),
      );
}
