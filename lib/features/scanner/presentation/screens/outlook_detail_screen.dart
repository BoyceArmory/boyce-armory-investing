import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/models/ticker_outlook_model.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/providers/auth_state_provider.dart';
import '../../data/taken_calls.dart';
import '../providers/outlook_providers.dart';
import '../widgets/call_extras.dart';
import '../widgets/outlook_card.dart';
import '../widgets/price_alerts_panel.dart';

/// Dec 17 2026: tap-through for an Outlook card. Dec 18: direction calls
/// first (UP / DOWN, the window, how each call type has done vs the
/// always-UP/DOWN baseline), then the 5 Ws of the trend, how often the trend
/// held, and the older trade-alert history.
class OutlookDetailScreen extends ConsumerWidget {
  const OutlookDetailScreen({super.key, required this.symbol});
  final String symbol;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<TickerOutlook?> async = ref.watch(tickerOutlookProvider(symbol));
    final AsyncValue<List<OutlookAlert>> alerts = ref.watch(outlookAlertsProvider(symbol));

    return Scaffold(
      backgroundColor: AppColors.obsidian,
      appBar: AppBar(
        backgroundColor: AppColors.obsidian,
        foregroundColor: AppColors.textPrimary,
        title: Text('$symbol trend'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop() ? context.pop() : context.go(RoutePaths.scanner),
        ),
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.gold)),
        error: (Object e, _) => _Message('Could not load the outlook.\n$e'),
        data: (TickerOutlook? o) {
          if (o == null) return const _Message('No outlook for this ticker yet.');
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
            children: <Widget>[
              _Header(o: o),
              const SizedBox(height: 10),
              _StatusBanner(o: o),
              const SizedBox(height: 10),
              CardChips(
                outlook: o,
                call: o.directionLatest.values.where((DirectionCall c) => c.isOpen).firstOrNull,
                now: DateTime.now(),
                alignEnd: false,
              ),
              if (o.live != null) ...<Widget>[
                const SizedBox(height: 12),
                LiveLevelsPanel(
                  live: o.live!,
                  now: DateTime.now(),
                  callPrice: o.directionLatest.values.where((DirectionCall c) => c.isOpen).firstOrNull?.price,
                ),
              ],
              const SizedBox(height: 12),
              PriceAlertsPanel(symbol: o.symbol, price: o.live?.price ?? o.price),
              const SizedBox(height: 14),
              const _SectionTitle('DIRECTION CALLS'),
              _DirectionSection(o: o),
              const SizedBox(height: 22),
              const _SectionTitle('THE TREND NOW — 5 Ws'),
              _FiveWs(o: o),
              const SizedBox(height: 22),
              const _SectionTitle('DID THE TREND HOLD?'),
              _Accuracy(o: o),
              const SizedBox(height: 22),
              const _SectionTitle('TRADE ALERT HISTORY'),
              alerts.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator(color: AppColors.gold)),
                ),
                error: (Object e, _) => _Muted('Could not load alerts: $e'),
                data: (List<OutlookAlert> list) => list.isEmpty
                    ? const _Muted('No CALL/PUT alerts on this ticker yet.')
                    : Column(children: <Widget>[for (final OutlookAlert a in list) _AlertRow(a: a)]),
              ),
            ],
          );
        },
      ),
    );
  }
}

String _time(DateTime? t) => t == null ? '—' : DateFormat('EEE h:mm a').format(t);
String _px(double? v) => v == null ? '—' : Formatters.price(v);

class _Header extends StatelessWidget {
  const _Header({required this.o});
  final TickerOutlook o;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(o.symbol,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 28, fontWeight: FontWeight.w800)),
        const SizedBox(width: 10),
        Text(_px(o.price), style: const TextStyle(color: AppColors.textSecondary, fontSize: 18)),
        const Spacer(),
        Text(o.updatedAt == null ? 'waiting for first read' : 'updated ${Formatters.timeAgo(o.updatedAt!)}',
            style: const TextStyle(color: AppColors.textTertiary, fontSize: 12)),
      ],
    );
  }
}

class _FiveWs extends StatelessWidget {
  const _FiveWs({required this.o});
  final TickerOutlook o;

  String _read(String label, OutlookRead r) {
    if (!o.hasRead) return '$label: waiting for the first 30-minute read';
    if (r.bias == OutlookBias.neutral) return '$label: NEUTRAL, no clear trend (score ${r.score})';
    return '$label: trending ${r.bias.word} (score ${r.score > 0 ? '+' : ''}${r.score})';
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, double?> lv = o.levels;
    final List<OutlookEvent> events = o.events;
    return _Panel(children: <Widget>[
      _W('Who', o.symbol),
      _W(
        'What',
        '${_read('Day', o.day)}\n${_read('Week', o.week)}\n'
            'Timeframes: ${<String>['5', '15', '30'].map((String tf) => '${tf}m ${o.tfs[tf]?.bias.word ?? '—'}').join(' · ')}'
            '${o.weakening ? '\n5m and 15m have turned against the day trend (weakening)' : ''}',
      ),
      _W(
        'When',
        'Day trend since ${_time(o.day.since)} at ${_px(o.day.callPrice)}\n'
            'Week trend since ${_time(o.week.since)} at ${_px(o.week.callPrice)}\n'
            'Re-checked every 30 minutes; 5m and 15m reads in between'
            '${o.earningsDate == null ? '' : '\nNext earnings: ${o.earningsDate}${o.earningsInDays == null ? '' : ' (in ${o.earningsInDays} days)'}'}',
      ),
      _W(
        'Where',
        'VWAP ${_px(lv['vwap'])} · Today\'s open ${_px(lv['dayOpen'])}\n'
            'Yesterday: close ${_px(lv['prevClose'])}, high ${_px(lv['pdh'])}, low ${_px(lv['pdl'])}\n'
            'Opening range ${_px(lv['orLow'])} – ${_px(lv['orHigh'])} · Week open ${_px(lv['weekOpen'])}',
      ),
      _W(
        'Why',
        <String>[
          if (o.day.why.isNotEmpty) 'Day: ${o.day.why}',
          if (o.week.why.isNotEmpty) 'Week: ${o.week.why}',
          if (o.rs != null || o.rvol != null || o.vix != null)
            'Context: ${<String>[
              if (o.rs != null) '${o.rs! >= 0 ? '+' : ''}${o.rs!.toStringAsFixed(2)}% vs SPY today',
              if (o.rvol != null) 'volume ${o.rvol!.toStringAsFixed(1)}x normal',
              if (o.vix != null) 'VIX ${o.vix!.toStringAsFixed(1)}',
            ].join(', ')}',
          if (o.earningsSoon) 'Earnings soon: reads are less reliable around earnings',
          if (events.isNotEmpty)
            'Today: ${events.map((OutlookEvent e) => '${e.label} on ${e.tf}m (${e.at == null ? '' : DateFormat('h:mm a').format(e.at!)})').join(', ')}',
        ].join('\n').ifEmpty('No read yet'),
        last: true,
      ),
    ]);
  }
}

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}

class _Accuracy extends StatelessWidget {
  const _Accuracy({required this.o});
  final TickerOutlook o;

  @override
  Widget build(BuildContext context) {
    final List<DayRecord> days = o.recentDays.reversed.toList();
    return _Panel(children: <Widget>[
      const _Row3('', 'Right', 'Always UP'),
      _Row3('10am trend, last 20 days', o.dayRecent.label, o.dayRecent.baseLabel),
      _Row3('10am trend, all time', o.headline.label, o.headline.baseLabel),
      _Row3('Week trend, last 12 weeks', o.weekRecent.label, o.weekRecent.baseLabel),
      for (final String tf in <String>['30', '15', '5'])
        if (o.intraday[tf] != null)
          _Row3('${tf}m reads, ${tf == '5' ? '30' : '60'} min later', o.intraday[tf]!.label, o.intraday[tf]!.baseLabel),
      const SizedBox(height: 8),
      const Text(
        'The trend read describes what the stock is doing now; it is not a forecast. '
        'This table checks whether it held: the 10:00 ET trend held if the stock closed on its side of the 10:00 price. '
        '"Always UP" is the same check for assuming UP every day. Backtests (2020-2026) found the 10am trend '
        'holds about as often as always UP, so treat it as context, not a signal. Neutral reads are not scored.',
        style: TextStyle(color: AppColors.textTertiary, fontSize: 11, height: 1.35),
      ),
      if (days.isNotEmpty) ...<Widget>[
        const SizedBox(height: 12),
        for (final DayRecord d in days) _DayRow(d: d),
      ],
    ]);
  }
}

class _DirectionSection extends StatelessWidget {
  const _DirectionSection({required this.o});
  final TickerOutlook o;

  @override
  Widget build(BuildContext context) {
    final List<DirectionCall> calls = o.directionLatest.values.toList()
      ..sort((DirectionCall a, DirectionCall b) =>
          (b.at ?? DateTime(2000)).compareTo(a.at ?? DateTime(2000)));
    final List<String> keys = kDirectionBaseline.keys
        .where((String k) => (o.directionStats[k]?.calls ?? 0) > 0)
        .toList();
    return _Panel(children: <Widget>[
      if (calls.isEmpty)
        const _Muted('No direction call on this ticker yet. Calls only fire when a setup appears: '
            'a dip in an uptrend or a squeeze breakout (daily, 10-day window), or a big-volume open (by the close).')
      else
        for (final DirectionCall c in calls) _DirectionCallRow(c: c, symbol: o.symbol, price: o.live?.price ?? o.price),
      const SizedBox(height: 10),
      const _Row3('', 'Hit', 'Baseline'),
      _Row3('All calls', o.directionAll.label, '—'),
      for (final String k in keys)
        _Row3(
          '${kDirectionEngineLabels[k.split('_').first] ?? k} · ${k.split('_').last}',
          o.directionStats[k]!.label,
          '${(kDirectionBaseline[k]! * 100).round()}%',
        ),
      const SizedBox(height: 8),
      const Text(
        'A call is a hit when the stock moved at least the minimum in the called direction by the end of its window '
        '(day calls: 0.1 x the daily range by the close; swing calls: 0.5 x the daily range after 10 trading days), '
        'a miss when it moved that far the other way, and flat otherwise. Baseline is how often always calling the same '
        'direction hit over the same window in the backtests; a call type only has an edge if it beats it. '
        'Whether to trade it, and how, is your call.',
        style: TextStyle(color: AppColors.textTertiary, fontSize: 11, height: 1.35),
      ),
    ]);
  }
}

/// Plain-English reason for a call, from the rule that made it.
String plainWhy(DirectionCall c) {
  final bool up = c.dir == OutlookBias.up;
  switch (c.engine) {
    case 'dip':
      return 'The stock is in an uptrend (it and SPY are above their 200-day '
          'averages) and just had a sharp pullback. Dips like this inside an '
          'uptrend have tended to bounce over the next two weeks.';
    case 'squeeze':
      return 'The stock had been trading in an unusually tight range and just '
          'closed above the top of it, while in an uptrend. Breakouts from '
          'tight ranges often keep going.';
    case 'dayvol':
      return 'The first 30 minutes traded at least 1.5x normal volume, and '
          'price is ${up ? 'above' : 'below'} VWAP, today\'s open and '
          'yesterday\'s close, and ${up ? 'stronger' : 'weaker'} than SPY. '
          'Heavy, one-sided opens often carry into the close.';
  }
  return '';
}

/// The lesson that explains the rule behind a call.
(String, String, String)? lessonFor(DirectionCall c) => switch (c.engine) {
      'dip' => ('technicals', 'pullback-entry', 'The Pullback Entry'),
      'squeeze' => ('technicals', 'range-break', 'Range Break'),
      'dayvol' => ('technicals', 'gaps', 'Gaps'),
      _ => null,
    };

class _DirectionCallRow extends ConsumerWidget {
  const _DirectionCallRow({required this.c, required this.symbol, this.price});
  final DirectionCall c;
  final String symbol;
  final double? price;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool taken = ref.watch(takenCallsProvider).asData?.value.contains(c.id) ?? false;
    final (String, String, String)? lesson = lessonFor(c);
    final String plain = plainWhy(c);
    final double? wrong = c.wrongPrice;
    final Color dirColor = OutlookCard.biasColor(c.dir);
    final Color resColor = switch (c.result) {
      'hit' => AppColors.bullish,
      'miss' => AppColors.bearish,
      'flat' => AppColors.textTertiary,
      _ => AppColors.gold,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Text('${c.dir.word} · ${c.windowLabel}',
                style: TextStyle(color: dirColor, fontSize: 14, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(
              '${c.engineLabel}'
              '${c.at == null ? '' : ' · called ${DateFormat('MMM d, h:mm a').format(c.at!)}'}'
              '${c.price == null ? '' : ' at ${_px(c.price)}'}',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            if (plain.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(plain,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.35)),
              ),
            if (c.why.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text('Signals: ${c.why}',
                    style: const TextStyle(color: AppColors.textTertiary, fontSize: 11, height: 1.3)),
              ),
            if (c.isOpen && wrong != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Wrong if it closes ${c.dir == OutlookBias.up ? 'below' : 'above'} ${_px(wrong)} ${c.windowLabel}',
                  style: const TextStyle(color: AppColors.bearish, fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            if (c.isOpen)
              Padding(
                padding: const EdgeInsets.only(top: 8, right: 8),
                child: CallProgressBar(call: c, price: price, now: DateTime.now(), compact: false),
              ),
            const SizedBox(height: 4),
            Wrap(spacing: 4, children: <Widget>[
              _MiniAction(
                icon: taken ? Icons.check_circle : Icons.add_task,
                label: taken ? 'I took it' : 'I took it?',
                color: taken ? AppColors.bullish : AppColors.gold,
                onTap: () async {
                  final user = ref.read(currentFirebaseUserProvider);
                  if (user == null) return;
                  await ref.read(takenCallsServiceProvider).setTaken(user.uid, c.id, !taken);
                },
              ),
              _MiniAction(
                icon: Icons.forum_outlined,
                label: 'Discuss',
                color: AppColors.gold,
                onTap: () => context.push(RoutePaths.chatRoomFor('call_${c.id}')),
              ),
              if (lesson != null)
                _MiniAction(
                  icon: Icons.school_outlined,
                  label: 'Learn: ${lesson.$3}',
                  color: AppColors.info,
                  onTap: () => context.push(RoutePaths.lessonsLessonFor(lesson.$1, lesson.$2)),
                ),
            ]),
          ]),
        ),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: <Widget>[
          Text(c.resultWord, style: TextStyle(color: resColor, fontSize: 14, fontWeight: FontWeight.w800)),
          if (!c.isOpen && c.moveLabel.isNotEmpty)
            Text('${c.moveLabel}${c.exit == null ? '' : ' to ${_px(c.exit)}'}',
                style: const TextStyle(color: AppColors.textTertiary, fontSize: 11)),
        ]),
      ]),
    );
  }
}

class _Row3 extends StatelessWidget {
  const _Row3(this.label, this.a, this.b);
  final String label;
  final String a;
  final String b;
  @override
  Widget build(BuildContext context) {
    final bool head = label.isEmpty;
    final TextStyle st = TextStyle(
      color: head ? AppColors.textTertiary : AppColors.textPrimary,
      fontSize: head ? 10 : 12,
      fontWeight: head ? FontWeight.w800 : FontWeight.w700,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: <Widget>[
        Expanded(
          child: Text(label,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        ),
        SizedBox(width: 92, child: Text(a, textAlign: TextAlign.right, style: st)),
        SizedBox(
          width: 92,
          child: Text(b,
              textAlign: TextAlign.right,
              style: st.copyWith(color: head ? AppColors.textTertiary : AppColors.textSecondary)),
        ),
      ]),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.d});
  final DayRecord d;
  @override
  Widget build(BuildContext context) {
    final DateTime? date = DateTime.tryParse(d.key);
    final OutlookBias? call = d.call;
    final String result = d.hit == null ? 'no call' : (d.hit! ? 'Right' : 'Wrong');
    final Color rc = d.hit == null ? AppColors.textTertiary : (d.hit! ? AppColors.bullish : AppColors.bearish);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: <Widget>[
        SizedBox(
          width: 70,
          child: Text(date == null ? d.key : DateFormat('EEE M/d').format(date),
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        ),
        SizedBox(
          width: 60,
          child: Text(call == null ? '—' : call.word,
              style: TextStyle(
                  color: call == null ? AppColors.textTertiary : OutlookCard.biasColor(call),
                  fontSize: 12,
                  fontWeight: FontWeight.w800)),
        ),
        SizedBox(
          width: 50,
          child: Text(result, style: TextStyle(color: rc, fontSize: 12, fontWeight: FontWeight.w700)),
        ),
        Expanded(
          child: Text(
            d.total == 0 ? '' : '30m reads ${d.hits} of ${d.total}',
            textAlign: TextAlign.right,
            style: const TextStyle(color: AppColors.textTertiary, fontSize: 11),
          ),
        ),
      ]),
    );
  }
}

/// Clear warning when the card is not getting data.
class _StatusBanner extends ConsumerWidget {
  const _StatusBanner({required this.o});
  final TickerOutlook o;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DateTime now = ref.watch(outlookClockProvider).asData?.value ?? DateTime.now();
    final List<TickerOutlook> all = ref.watch(tickerOutlooksProvider).asData?.value ?? <TickerOutlook>[o];
    final OutlookStatus st = outlookStatus(o, all, now);
    if (st == OutlookStatus.live) {
      return const Align(alignment: Alignment.centerLeft, child: StatusBadge(status: OutlookStatus.live));
    }
    if (st == OutlookStatus.marketClosed) {
      return Text(
        '${marketClosedLabel(now)} · showing the last read',
        style: const TextStyle(color: AppColors.textTertiary, fontSize: 12, fontWeight: FontWeight.w700),
      );
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bearish.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.bearish),
      ),
      child: Text(
        o.mainReadAt == null
            ? 'NOT UPDATING: this card has not received any data yet, so it is not working.'
            : 'NOT UPDATING: no new data since ${DateFormat('h:mm a').format(o.mainReadAt!)}. '
                'This card is not working right now. The trend below is old; do not trade from it.',
        style: const TextStyle(color: AppColors.bearish, fontSize: 13, fontWeight: FontWeight.w700, height: 1.35),
      ),
    );
  }
}

class _AlertRow extends StatelessWidget {
  const _AlertRow({required this.a});
  final OutlookAlert a;
  @override
  Widget build(BuildContext context) {
    final Color side = a.isCall ? AppColors.bullish : AppColors.bearish;
    final double? r = a.rMultiple;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.graphite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.steel),
      ),
      child: Row(children: <Widget>[
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Text('${a.side} · ${a.lengthLabel} · ${a.strategyLabel}',
                style: TextStyle(color: side, fontSize: 13, fontWeight: FontWeight.w800)),
            const SizedBox(height: 3),
            Text(
              '${a.at == null ? '' : '${DateFormat('MMM d, h:mm a').format(a.at!)} · '}'
              'entry ${_px(a.entry)} · stop ${_px(a.stop)} · target ${_px(a.target)}',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                a.pushed == null
                    ? 'push: waiting for result'
                    : a.pushed!
                        ? 'pushed to phones'
                        : 'not pushed${a.pushReason == null || a.pushReason!.isEmpty ? '' : ' (${a.pushReason})'}',
                style: const TextStyle(color: AppColors.textTertiary, fontSize: 10),
              ),
            ),
          ]),
        ),
        const SizedBox(width: 8),
        Text(
          !a.closed || r == null ? 'Open' : '${r >= 0 ? '+' : ''}${r.toStringAsFixed(1)}R',
          style: TextStyle(
            color: !a.closed || r == null ? AppColors.gold : (r >= 0 ? AppColors.bullish : AppColors.bearish),
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ]),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.graphite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.steel),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
      );
}

class _W extends StatelessWidget {
  const _W(this.label, this.text, {this.last = false});
  final String label;
  final String text;
  final bool last;
  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(bottom: last ? 0 : 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          SizedBox(
            width: 56,
            child: Text(label.toUpperCase(),
                style: const TextStyle(
                    color: AppColors.gold, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.6)),
          ),
          Expanded(
            child: Text(text,
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, height: 1.35)),
          ),
        ]),
      );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: const TextStyle(
                color: AppColors.textTertiary, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)),
      );
}

class _Muted extends StatelessWidget {
  const _Muted(this.text);
  final String text;
  @override
  Widget build(BuildContext context) =>
      Text(text, style: const TextStyle(color: AppColors.textTertiary, fontSize: 13));
}

class _Message extends StatelessWidget {
  const _Message(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(text, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary)),
        ),
      );
}



class _MiniAction extends StatelessWidget {
  const _MiniAction({required this.icon, required this.label, required this.color, required this.onTap});
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        minimumSize: const Size(0, 32),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      icon: Icon(icon, size: 15),
      label: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}
