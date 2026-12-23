import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/growth_service.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/models/direction_record_model.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../data/home_overview_model.dart';
import '../providers/home_providers.dart';

/// Desk Performance on Home, two parts:
///  1. MY TRADES: Jonathan's actual posted trades (win rate, average win and
///     loss, best and worst). Tap opens the Performance screen with the full
///     trade history.
///  2. DIRECTION CALLS (Dec 19 2026): how often the scanner's UP/DOWN calls
///     hit vs the always-UP/DOWN baseline since the Dec 17 reset, no verdict
///     before 30 graded calls. Tap opens the Track Record screen.
/// Either part hides when it has nothing to show.
class DeskPerformanceCard extends ConsumerWidget {
  const DeskPerformanceCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(homeOverviewStreamProvider);

    return async.maybeWhen(
      data: (o) {
        final DeskPerformance? p = o.performance;
        final DeskDirection? d = o.deskDirection;
        if (d != null) GrowthService.maybeAskForReview(d); // once per session, after a recent Hit
        final bool hasTrades = p != null && p.totalTrades > 0;
        if (!hasTrades && d == null) return const SizedBox.shrink();

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/backgrounds/blank_backgrounds.png'),
              fit: BoxFit.cover,
              opacity: 0.20,
            ),
          ),
          child: Column(
            children: <Widget>[
              const Icon(Icons.insights_outlined, color: AppColors.gold, size: 20),
              const SizedBox(height: 8),
              const Text(
                'DESK PERFORMANCE',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.gold, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1.2),
              ),
              if (hasTrades) _MyTrades(p: p),
              if (hasTrades && d != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Divider(height: 1, color: Colors.white.withValues(alpha: 0.10)),
                ),
              if (d != null) _DirectionCalls(d: d, compact: hasTrades),
            ],
          ),
        );
      },
      orElse: () => const SizedBox.shrink(),
    );
  }
}

class _MyTrades extends StatelessWidget {
  const _MyTrades({required this.p});
  final DeskPerformance p;

  @override
  Widget build(BuildContext context) {
    final Color winColor = p.winRate >= 60
        ? AppColors.bullish
        : (p.winRate >= 50 ? AppColors.warning : AppColors.bearish);
    return InkWell(
      onTap: () => context.go(RoutePaths.performance),
      borderRadius: BorderRadius.circular(12),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Column(
          children: <Widget>[
            Text(
              'My trades · ${p.totalTrades} tracked',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.60), fontSize: 11, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 18),
            Row(
              children: <Widget>[
                Expanded(child: _Stat(label: 'WIN RATE', value: '${p.winRate.toStringAsFixed(1)}%', color: winColor)),
                Expanded(child: _Stat(label: 'AVG WIN', value: '+${p.avgGainPct.toStringAsFixed(1)}%', color: AppColors.bullish)),
                Expanded(child: _Stat(label: 'AVG LOSS', value: '-${p.avgLossPct.abs().toStringAsFixed(1)}%', color: AppColors.bearish)),
              ],
            ),
            if (p.bestTradePct > 0 || p.worstTradePct != 0) ...<Widget>[
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  if (p.bestTradePct > 0)
                    _Tag(icon: Icons.arrow_upward, text: 'Best ${p.bestTradeSymbol == null ? '' : '${p.bestTradeSymbol} '}+${p.bestTradePct.toStringAsFixed(1)}%', color: AppColors.bullish),
                  if (p.bestTradePct > 0 && p.worstTradePct != 0) const SizedBox(width: 18),
                  if (p.worstTradePct != 0)
                    _Tag(icon: Icons.arrow_downward, text: 'Worst ${p.worstTradeSymbol == null ? '' : '${p.worstTradeSymbol} '}${p.worstTradePct.toStringAsFixed(1)}%', color: AppColors.bearish),
                ],
              ),
            ],
            const SizedBox(height: 10),
            const Text('See my trades ›', style: TextStyle(color: AppColors.gold, fontSize: 12, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}

class _DirectionCalls extends StatelessWidget {
  const _DirectionCalls({required this.d, required this.compact});
  final DeskDirection d;

  /// Shorter layout when it sits under My trades.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final double? hit = d.hitPct;
    final double? base = d.baselinePct;
    final Color hitColor = hit == null || base == null
        ? Colors.white
        : !d.enoughForVerdict
            ? AppColors.gold
            : (hit > base ? AppColors.bullish : AppColors.bearish);
    String pct(double? v) => v == null ? '—' : '${v > 0 ? '+' : ''}${v.toStringAsFixed(1)}%';

    return InkWell(
      onTap: () => context.push(RoutePaths.directionRecord),
      borderRadius: BorderRadius.circular(12),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Column(
        children: <Widget>[
          Text(
            d.graded == 0
                ? 'Scanner direction calls since Dec 17 · none graded yet'
                : 'Scanner direction calls since Dec 17 · ${d.graded} graded${d.open > 0 ? ' · ${d.open} open' : ''}',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.60), fontSize: 11, fontWeight: FontWeight.w500),
          ),
          SizedBox(height: compact ? 12 : 18),
          Row(
            children: <Widget>[
              Expanded(
                child: _Stat(
                  label: 'HIT RATE',
                  value: hit == null ? '—' : '${hit.toStringAsFixed(0)}%',
                  sub: base == null ? null : 'baseline ${base.toStringAsFixed(0)}%',
                  color: hitColor,
                  size: compact ? 17 : 20,
                ),
              ),
              Expanded(
                child: _Stat(label: 'MOVE FOR', value: pct(d.avgBestPct), sub: 'avg best', color: AppColors.bullish, size: compact ? 17 : 20),
              ),
              Expanded(
                child: _Stat(
                  label: 'AGAINST',
                  value: d.avgWorstPct == null ? '—' : '-${d.avgWorstPct!.toStringAsFixed(1)}%',
                  sub: 'avg worst',
                  color: AppColors.bearish,
                  size: compact ? 17 : 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            d.graded == 0 ? 'Calls are graded when their window ends' : d.verdict,
            textAlign: TextAlign.center,
            style: TextStyle(color: d.enoughForVerdict ? hitColor : Colors.white.withValues(alpha: 0.70), fontSize: 12, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          const Text('See every call ›', style: TextStyle(color: AppColors.gold, fontSize: 12, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.icon, required this.text, required this.color});
  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color, this.sub, this.size = 20});

  final String label;
  final String value;
  final Color color;
  final String? sub;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.gold, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.8),
        ),
        const SizedBox(height: 6),
        Text(value, textAlign: TextAlign.center, style: AppTypography.mono(size: size, weight: FontWeight.w900, color: color)),
        if (sub != null) ...<Widget>[
          const SizedBox(height: 2),
          Text(sub!, textAlign: TextAlign.center, style: TextStyle(color: Colors.white.withValues(alpha: 0.45), fontSize: 10)),
        ],
      ],
    );
  }
}
