import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/models/direction_record_model.dart';
import '../../../../core/providers/api_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../scanner/data/taken_calls.dart';

/// Every direction call since the Dec 17 reset, newest first, hits and
/// misses alike. GET /api/market/direction-record (cached 60 s on the backend).
final AutoDisposeFutureProvider<DirectionRecord> directionRecordProvider =
    FutureProvider.autoDispose<DirectionRecord>((Ref ref) async {
  final dynamic raw = await ref.watch(apiClientProvider).getJson('/api/market/direction-record');
  return DirectionRecord.fromJson(Map<String, dynamic>.from(raw as Map));
});

/// Dec 19 2026: the public track record. Stock direction only: each call
/// says UP or DOWN over a window and is graded Hit / Miss / Flat when the
/// window ends. Nothing here is financial advice.
class DirectionTrackRecordScreen extends ConsumerStatefulWidget {
  const DirectionTrackRecordScreen({super.key});

  @override
  ConsumerState<DirectionTrackRecordScreen> createState() => _DirectionTrackRecordScreenState();
}

class _DirectionTrackRecordScreenState extends ConsumerState<DirectionTrackRecordScreen> {
  // Dec 19 2026: "Calls I took" shows the user's own record (from the
  // "I took it" button on a ticker's direction calls).
  bool _mine = false;

  @override
  Widget build(BuildContext context) {
    final AsyncValue<DirectionRecord> async = ref.watch(directionRecordProvider);
    final Set<String> taken = ref.watch(takenCallsProvider).asData?.value ?? const <String>{};
    return Scaffold(
      backgroundColor: AppColors.obsidian,
      appBar: AppBar(
        backgroundColor: AppColors.obsidian,
        title: const Text('Track record', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: RefreshIndicator(
        color: AppColors.gold,
        backgroundColor: AppColors.graphite,
        onRefresh: () => ref.refresh(directionRecordProvider.future),
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator(color: AppColors.gold)),
          error: (Object e, _) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24),
            children: const <Widget>[
              SizedBox(height: 80),
              Text('Could not load the track record. Pull down to try again.',
                  textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary)),
            ],
          ),
          data: (DirectionRecord r) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
            children: <Widget>[
              _Summary(s: r.summary),
              const SizedBox(height: 14),
              Row(children: <Widget>[
                ChoiceChip(
                  label: const Text('Every call'),
                  selected: !_mine,
                  onSelected: (_) => setState(() => _mine = false),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text('Calls I took (${taken.length})'),
                  selected: _mine,
                  onSelected: (_) => setState(() => _mine = true),
                ),
              ]),
              if (_mine) _MyRecord(calls: r.calls.where((DeskCall c) => taken.contains(c.id)).toList()),
              const SizedBox(height: 18),
              Text(_mine ? 'CALLS I TOOK' : 'EVERY CALL', style: const TextStyle(color: AppColors.gold, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
              const SizedBox(height: 8),
              if (_mine && !r.calls.any((DeskCall c) => taken.contains(c.id)))
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Text('No calls marked yet. Open a ticker and tap "I took it?" on a direction call you traded.',
                      textAlign: TextAlign.center, style: TextStyle(color: AppColors.textTertiary)),
                )
              else if (r.calls.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Text('No direction calls yet. Day calls can fire at 10:00 AM ET; swing calls after a daily close.',
                      textAlign: TextAlign.center, style: TextStyle(color: AppColors.textTertiary)),
                )
              else
                for (final DeskCall c in r.calls)
                  if (!_mine || taken.contains(c.id)) _CallRow(c: c),
              const SizedBox(height: 18),
              const Text(
                'How calls are graded: a call is a Hit when the stock moved at least the minimum the called way by the '
                'end of its window (day calls by the close, swing calls after 10 trading days), a Miss when it moved that '
                'far the other way, and Flat otherwise. The baseline is how often always calling the same direction hit '
                'in the backtests. Every call is listed, including misses. This is information, not financial advice; '
                'whether and how to trade is your decision.',
                style: TextStyle(color: AppColors.textTertiary, fontSize: 11, height: 1.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.s});
  final DeskDirection s;

  @override
  Widget build(BuildContext context) {
    Widget box(String k, String v, {Color color = Colors.white, String? sub}) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            decoration: BoxDecoration(
              color: AppColors.graphite,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.steel),
            ),
            child: Column(children: <Widget>[
              Text(k, style: const TextStyle(color: AppColors.gold, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.8)),
              const SizedBox(height: 6),
              Text(v, style: AppTypography.mono(size: 18, weight: FontWeight.w900, color: color)),
              if (sub != null) ...<Widget>[
                const SizedBox(height: 2),
                Text(sub, style: const TextStyle(color: AppColors.textTertiary, fontSize: 10)),
              ],
            ]),
          ),
        );
    final Color hc = s.hitPct == null || s.baselinePct == null || !s.enoughForVerdict
        ? Colors.white
        : (s.hitPct! > s.baselinePct! ? AppColors.bullish : AppColors.bearish);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(children: <Widget>[
          box('HIT RATE', s.hitPct == null ? '—' : '${s.hitPct!.toStringAsFixed(0)}%', color: hc,
              sub: s.baselinePct == null ? null : 'baseline ${s.baselinePct!.toStringAsFixed(0)}%'),
          const SizedBox(width: 8),
          box('GRADED', '${s.graded}', sub: '${s.hit} hit · ${s.miss} miss · ${s.flat} flat'),
          const SizedBox(width: 8),
          box('OPEN', '${s.open}', sub: 'still in window'),
        ]),
        const SizedBox(height: 10),
        Text(
          s.graded == 0 ? 'Calls are graded when their window ends.' : s.verdict,
          textAlign: TextAlign.center,
          style: TextStyle(color: s.enoughForVerdict ? hc : AppColors.textSecondary, fontWeight: FontWeight.w800, fontSize: 13),
        ),
      ],
    );
  }
}

class _CallRow extends StatelessWidget {
  const _CallRow({required this.c});
  final DeskCall c;

  @override
  Widget build(BuildContext context) {
    final Color dirColor = c.up ? AppColors.bullish : AppColors.bearish;
    final Color resColor = switch (c.result) {
      'hit' => AppColors.bullish,
      'miss' => AppColors.bearish,
      'flat' => AppColors.textTertiary,
      _ => AppColors.gold,
    };
    final double? mv = c.movePct;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.graphite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.steel),
      ),
      child: Row(children: <Widget>[
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Row(children: <Widget>[
              Text(c.symbol, style: AppTypography.mono(size: 15, weight: FontWeight.w800, color: Colors.white)),
              const SizedBox(width: 8),
              Icon(c.up ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded, size: 14, color: dirColor),
              Text(' ${c.dirWord} · ${c.windowLabel}',
                  style: TextStyle(color: dirColor, fontSize: 12, fontWeight: FontWeight.w800)),
            ]),
            const SizedBox(height: 3),
            Text(
              '${c.label} · from \$${c.price.toStringAsFixed(2)}'
              '${c.calledAt == null ? '' : ' · ${DateFormat('MMM d, h:mm a').format(c.calledAt!)}'}',
              style: const TextStyle(color: AppColors.textTertiary, fontSize: 11),
            ),
          ]),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: <Widget>[
          Text(c.resultWord, style: TextStyle(color: resColor, fontSize: 14, fontWeight: FontWeight.w800)),
          if (!c.open && mv != null)
            Text('${mv > 0 ? '+' : ''}${mv.toStringAsFixed(2)}%',
                style: const TextStyle(color: AppColors.textTertiary, fontSize: 11)),
        ]),
      ]),
    );
  }
}


class _MyRecord extends StatelessWidget {
  const _MyRecord({required this.calls});
  final List<DeskCall> calls;

  @override
  Widget build(BuildContext context) {
    final List<DeskCall> graded = calls.where((DeskCall c) => !c.open).toList();
    final int hit = graded.where((DeskCall c) => c.result == 'hit').length;
    final String rate = graded.isEmpty ? '-' : '${(hit * 100 / graded.length).round()}%';
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        graded.isEmpty
            ? 'You marked ${calls.length} call${calls.length == 1 ? '' : 's'}; none graded yet.'
            : 'Your calls: $hit of ${graded.length} graded hit ($rate). ${calls.length - graded.length} still open.',
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w700),
      ),
    );
  }
}
