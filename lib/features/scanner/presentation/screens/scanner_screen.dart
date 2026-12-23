import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/models/ticker_outlook_model.dart';
import '../../../../core/providers/auth_state_provider.dart';
import '../../../../core/services/engagement_service.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/ticker_logo.dart';
import '../../../../shared/animations/fade_slide_in.dart';
import '../../../../shared/widgets/empty_alert_card.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/premium_gate.dart';
import '../../../../shared/widgets/responsive_container.dart';
import '../../../../shared/widgets/snooze_indicator_strip.dart';
import '../providers/outlook_providers.dart';
import '../widgets/scanner_card_skeleton.dart';
import '../widgets/ss_grade_panel.dart';
import '../widgets/trend_ticker_card.dart';

/// Dec 18 2026: the Scanner tab is one permanent card per watchlist ticker,
/// in two tabs: Day (today's trend + the day direction call, graded by the
/// close) and Swing (the week trend + the 10-day dip / squeeze calls). Cards
/// use the bull / bear artwork and switch with the trend. Stock direction
/// only; LEAPS and the old CALL/PUT alert feed are gone from this screen
/// (alert detail pages still open from notifications).
class ScannerScreen extends ConsumerWidget {
  const ScannerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showSS = ref.watch(canSeeSSProvider);
    return _ScannerContent(key: ValueKey(showSS), showSS: showSS);
  }
}

class _ScannerContent extends ConsumerStatefulWidget {
  const _ScannerContent({super.key, required this.showSS});
  final bool showSS;

  @override
  ConsumerState<_ScannerContent> createState() => _ScannerContentState();
}

class _ScannerContentState extends ConsumerState<_ScannerContent> with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  _Filter _filter = _Filter.all;
  bool _compact = false;

  static const List<TrendMode> _modes = <TrendMode>[TrendMode.day, TrendMode.swing];
  late final List<String> _labels;

  @override
  void initState() {
    super.initState();
    _labels = widget.showSS ? const ['Day', 'Swing', 'SS'] : const ['Day', 'Swing'];
    _tabs = TabController(length: _labels.length, vsync: this);
    _tabs.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  /// Open calls first (newest first), then cards with a trend, then watchlist order.
  /// Dec 19 2026: tickers the user starred come first, then the rest.
  List<TickerOutlook> _ordered(List<TickerOutlook> list, TrendMode mode) {
    final Set<String> starred = ref.read(watchlistProvider);
    int score(TickerOutlook o) {
      final int star = starred.contains(o.symbol.toUpperCase()) ? 0 : 3;
      final DirectionCall? c = directionCallFor(o, mode);
      if (c != null && c.isOpen) return star;
      return star + (trendBiasFor(o, mode) == OutlookBias.neutral ? 2 : 1);
    }

    final List<TickerOutlook> out = List<TickerOutlook>.of(list)
      ..sort((TickerOutlook a, TickerOutlook b) {
        final int s = score(a).compareTo(score(b));
        if (s != 0) return s;
        if (score(a) % 3 == 0) {
          final DateTime ta = directionCallFor(a, mode)?.at ?? DateTime(2000);
          final DateTime tb = directionCallFor(b, mode)?.at ?? DateTime(2000);
          final int t = tb.compareTo(ta);
          if (t != 0) return t;
        }
        return a.rank.compareTo(b.rank);
      });
    return out;
  }

  bool _keep(TickerOutlook o, TrendMode mode, Set<String> starred) {
    final DirectionCall? c = directionCallFor(o, mode);
    return switch (_filter) {
      _Filter.all => true,
      _Filter.open => c != null && c.isOpen,
      _Filter.starred => starred.contains(o.symbol.toUpperCase()),
      _Filter.bull => trendBiasFor(o, mode) == OutlookBias.up,
      _Filter.bear => trendBiasFor(o, mode) == OutlookBias.down,
    };
  }

  @override
  Widget build(BuildContext context) {
    final bool isAdmin = ref.watch(isAdminProvider);
    final bool canSee = ref.watch(canSeeOutlookProvider);
    final bool ssSelected = widget.showSS && _tabs.index == 2;
    final TrendMode mode = _modes[ssSelected ? 0 : _tabs.index];
    ref.watch(watchlistProvider); // re-sort when a star changes
    final AsyncValue<List<TickerOutlook>> async = ref.watch(sortedOutlooksProvider);
    final DateTime now = ref.watch(outlookClockProvider).asData?.value ?? DateTime.now();

    return Scaffold(
      backgroundColor: AppColors.obsidian,
      body: SafeArea(
        bottom: false,
        child: ResponsiveContainer(
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Image.asset(
                  'assets/buttons/scanner_button.png',
                  fit: BoxFit.contain,
                  width: double.infinity,
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 6),
                child: SnoozeIndicatorStrip(compact: true),
              ),
              if (isAdmin && !ssSelected)
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: _OutlookVisibilitySwitch(),
                ),
              _ModeTabs(controller: _tabs, labels: _labels),
              const SizedBox(height: 8),
              Expanded(
                child: ssSelected ? const SSGradePanel() : PremiumGate(
                  featureName: 'Scanner',
                  description: 'Live day and swing direction calls on every ticker are a premium '
                      'subscriber benefit. Upgrade to unlock the full scanner.',
                  child: !canSee
                      ? ListView(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                          children: const <Widget>[
                            EmptyAlertCard(
                              eyebrow: 'COMING SOON',
                              title: 'Ticker cards are on their way',
                              message: 'Day and swing direction cards for every ticker on the watchlist '
                                  'will appear here shortly.',
                              icon: Icons.radar_outlined,
                            ),
                          ],
                        )
                      : RefreshIndicator(
                          color: AppColors.gold,
                          backgroundColor: AppColors.graphite,
                          onRefresh: () async {
                            ref.invalidate(tickerOutlooksProvider);
                            ref.invalidate(outlookWatchlistProvider);
                          },
                          child: async.when(
                            loading: () => ListView.separated(
                              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                              itemCount: 4,
                              separatorBuilder: (_, __) => const SizedBox(height: 14),
                              itemBuilder: (_, __) => const ScannerCardSkeleton(),
                            ),
                            error: (Object e, _) => ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: <Widget>[
                                SizedBox(
                                  height: MediaQuery.sizeOf(context).height * 0.6,
                                  child: ErrorState(
                                    message: 'Could not load the ticker cards.',
                                    details: e.toString(),
                                    onRetry: () => ref.invalidate(tickerOutlooksProvider),
                                  ),
                                ),
                              ],
                            ),
                            data: (List<TickerOutlook> list) {
                              final Set<String> starred = ref.read(watchlistProvider);
                              final List<TickerOutlook> all = _ordered(list, mode);
                              final List<TickerOutlook> cards =
                                  all.where((TickerOutlook o) => _keep(o, mode, starred)).toList();
                              return ListView.separated(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                                itemCount: cards.length + 1,
                                separatorBuilder: (_, __) => SizedBox(height: _compact ? 6 : 14),
                                itemBuilder: (BuildContext c, int i) {
                                  if (i == 0) {
                                    return Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: <Widget>[
                                        _ModeNote(mode: mode),
                                        const SizedBox(height: 10),
                                        _SummaryBar(
                                          all: all,
                                          mode: mode,
                                          filter: _filter,
                                          compact: _compact,
                                          onFilter: (_Filter f) => setState(() => _filter = f),
                                          onCompact: () => setState(() => _compact = !_compact),
                                        ),
                                        if (cards.isEmpty)
                                          const Padding(
                                            padding: EdgeInsets.only(top: 24),
                                            child: Text('No tickers match this filter.',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(color: AppColors.textTertiary, fontSize: 13)),
                                          ),
                                      ],
                                    );
                                  }
                                  final TickerOutlook o = cards[i - 1];
                                  if (_compact) return _CompactRow(outlook: o, mode: mode);
                                  return FadeSlideIn(
                                    delay: Duration(milliseconds: 30 * (i - 1).clamp(0, 10)),
                                    child: TrendTickerCard(
                                      outlook: o,
                                      mode: mode,
                                      status: outlookStatus(o, list, now),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One line under the tabs saying what the cards in this tab mean.
class _ModeNote extends StatelessWidget {
  const _ModeNote({required this.mode});
  final TrendMode mode;

  @override
  Widget build(BuildContext context) {
    return Text(
      mode == TrendMode.day
          ? 'Day: the trend right now and the day call, graded at the close. Calls fire at 10:00 AM ET on a big-volume open.'
          : 'Swing: the week trend and the 10-day calls (dip in an uptrend, squeeze breakout), graded after 10 trading days.',
      style: const TextStyle(color: AppColors.textTertiary, fontSize: 12, height: 1.35),
    );
  }
}

class _ModeTabs extends StatelessWidget {
  const _ModeTabs({required this.controller, required this.labels});
  final TabController controller;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.graphite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.steel),
      ),
      padding: const EdgeInsets.all(4),
      child: TabBar(
        controller: controller,
        isScrollable: false,
        labelPadding: EdgeInsets.zero,
        indicator: BoxDecoration(
          color: AppColors.gold.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.55)),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: AppColors.gold,
        unselectedLabelColor: AppColors.textSecondary,
        labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.6),
        unselectedLabelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.6),
        tabs: <Widget>[for (final String l in labels) Tab(text: l)],
      ),
    );
  }
}

/// Admin controls: who sees the Outlook cards, and which tickers are on
/// the watchlist (system_config/watchlist, read live by the backend).
class _OutlookVisibilitySwitch extends ConsumerWidget {
  const _OutlookVisibilitySwitch();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String vis = ref.watch(outlookVisibilityProvider).asData?.value ?? 'admin';
    final bool all = vis == 'all';
    return Row(
      children: <Widget>[
        const Text(
          'Ticker cards',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w700),
        ),
        const SizedBox(width: 6),
        TextButton(
          onPressed: () => _editWatchlist(context, ref),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.gold,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            minimumSize: const Size(0, 32),
          ),
          child: const Text('Edit watchlist', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
        ),
        const Spacer(),
        Text(
          all ? 'Everyone' : 'Admin only',
          style: TextStyle(
            color: all ? AppColors.gold : AppColors.textTertiary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        Switch(
          value: all,
          activeThumbColor: AppColors.gold,
          onChanged: (bool v) async {
            try {
              await ref.read(outlookRepositoryProvider).setVisibility(
                    v ? 'all' : 'admin',
                    uid: ref.read(currentFirebaseUserProvider)?.uid,
                  );
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Could not change visibility: $e')),
                );
              }
            }
          },
        ),
      ],
    );
  }

  Future<void> _editWatchlist(BuildContext context, WidgetRef ref) async {
    final List<String> saved = ref.read(outlookWatchlistProvider).asData?.value ?? const <String>[];
    final List<String> current = saved.isNotEmpty
        ? saved
        : (ref.read(tickerOutlooksProvider).asData?.value ?? const <TickerOutlook>[])
            .map((TickerOutlook o) => o.symbol)
            .toList();
    final TextEditingController ctl = TextEditingController(text: current.join(', '));
    final String? result = await showDialog<String>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        backgroundColor: AppColors.graphite,
        title: const Text('Scanner watchlist', style: TextStyle(color: AppColors.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'Tickers, comma separated, in display order. Alerts and outlook cards '
              'follow this list within seconds. New tickers also need their '
              'TradingView alerts created.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: ctl,
              maxLines: 4,
              textCapitalization: TextCapitalization.characters,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(hintText: 'SPY, AAPL, NFLX'),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, ctl.text), child: const Text('Save')),
        ],
      ),
    );
    ctl.dispose();
    if (result == null) return;
    final List<String> symbols = result
        .split(RegExp(r'[\s,]+'))
        .map((String s) => s.trim().toUpperCase())
        .where((String s) => RegExp(r'^[A-Z.\-]{1,10}$').hasMatch(s))
        .toSet()
        .toList();
    try {
      await ref.read(outlookRepositoryProvider).saveWatchlist(
            symbols,
            uid: ref.read(currentFirebaseUserProvider)?.uid,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Watchlist saved: ${symbols.length} tickers')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save the watchlist: $e')),
        );
      }
    }
  }
}


enum _Filter { all, open, starred, bull, bear }

/// "5 up · 3 down · 2 open calls" plus filter chips and the list/card switch.
class _SummaryBar extends StatelessWidget {
  const _SummaryBar({
    required this.all,
    required this.mode,
    required this.filter,
    required this.compact,
    required this.onFilter,
    required this.onCompact,
  });
  final List<TickerOutlook> all;
  final TrendMode mode;
  final _Filter filter;
  final bool compact;
  final ValueChanged<_Filter> onFilter;
  final VoidCallback onCompact;

  @override
  Widget build(BuildContext context) {
    int up = 0, down = 0, open = 0;
    for (final TickerOutlook o in all) {
      final OutlookBias b = trendBiasFor(o, mode);
      if (b == OutlookBias.up) up++;
      if (b == OutlookBias.down) down++;
      final DirectionCall? c = directionCallFor(o, mode);
      if (c != null && c.isOpen) open++;
    }
    Widget chip(_Filter f, String label) {
      final bool on = filter == f;
      return Padding(
        padding: const EdgeInsets.only(right: 6),
        child: ChoiceChip(
          label: Text(label),
          selected: on,
          onSelected: (_) => onFilter(on ? _Filter.all : f),
          showCheckmark: false,
          visualDensity: VisualDensity.compact,
          labelStyle: TextStyle(
            color: on ? AppColors.gold : AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
          backgroundColor: AppColors.graphite,
          selectedColor: AppColors.gold.withValues(alpha: 0.16),
          side: BorderSide(color: on ? AppColors.gold.withValues(alpha: 0.6) : AppColors.steel),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text('$up up', style: const TextStyle(color: AppColors.bullish, fontSize: 13, fontWeight: FontWeight.w800)),
            const Text('  ·  ', style: TextStyle(color: AppColors.textTertiary)),
            Text('$down down', style: const TextStyle(color: AppColors.bearish, fontSize: 13, fontWeight: FontWeight.w800)),
            const Text('  ·  ', style: TextStyle(color: AppColors.textTertiary)),
            Text('$open open call${open == 1 ? '' : 's'}',
                style: const TextStyle(color: AppColors.gold, fontSize: 13, fontWeight: FontWeight.w800)),
            const Spacer(),
            IconButton(
              tooltip: compact ? 'Show cards' : 'Show list',
              onPressed: onCompact,
              visualDensity: VisualDensity.compact,
              icon: Icon(compact ? Icons.view_agenda_outlined : Icons.view_list, color: AppColors.textSecondary),
            ),
          ],
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              chip(_Filter.open, 'Open calls'),
              chip(_Filter.starred, 'Starred'),
              chip(_Filter.bull, 'Up'),
              chip(_Filter.bear, 'Down'),
            ],
          ),
        ),
      ],
    );
  }
}

/// One line per ticker for the list view.
class _CompactRow extends StatelessWidget {
  const _CompactRow({required this.outlook, required this.mode});
  final TickerOutlook outlook;
  final TrendMode mode;

  @override
  Widget build(BuildContext context) {
    final TickerOutlook o = outlook;
    final OutlookBias b = trendBiasFor(o, mode);
    final DirectionCall? c = directionCallFor(o, mode);
    final Color color = switch (b) {
      OutlookBias.up => AppColors.bullish,
      OutlookBias.down => AppColors.bearish,
      OutlookBias.neutral => AppColors.textSecondary,
    };
    final double? price = o.live?.price ?? o.price;
    final String call = c == null
        ? 'no call'
        : c.isOpen
            ? '${c.dir.word} call open'
            : '${c.dir.word} ${c.resultWord}'.trim();
    return InkWell(
      onTap: () => context.push(RoutePaths.outlookDetailFor(o.symbol)),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.graphite,
          borderRadius: BorderRadius.circular(12),
          border: Border(left: BorderSide(color: color, width: 3)),
        ),
        child: Row(
          children: <Widget>[
            TickerLogo(symbol: o.symbol, size: 26, borderRadius: 7),
            const SizedBox(width: 10),
            SizedBox(
              width: 62,
              child: Text(o.symbol,
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w800)),
            ),
            Text(b == OutlookBias.neutral ? 'NO TREND' : b.word,
                style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w800)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(call,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: c != null && c.isOpen ? AppColors.gold : AppColors.textTertiary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  )),
            ),
            Text(price == null ? '—' : Formatters.price(price),
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w700)),
            const Icon(Icons.chevron_right, color: AppColors.textTertiary, size: 18),
          ],
        ),
      ),
    );
  }
}
