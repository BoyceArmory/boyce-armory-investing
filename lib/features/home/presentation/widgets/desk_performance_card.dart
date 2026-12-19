import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/models/direction_record_model.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../providers/home_providers.dart';

/// Dec 19 2026: Desk Performance now tracks the direction calls (did the
/// stock move the way we called?), since the Dec 17 reset. Graded calls
/// only; the hit rate is shown against the always-UP/DOWN baseline, and no
/// verdict is given before 30 graded calls. Tap opens the full track record.
class DeskPerformanceCard extends ConsumerWidget {
  const DeskPerformanceCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(homeOverviewStreamProvider);

    return async.maybeWhen(
      data: (o) {
        final DeskDirection? d = o.deskDirection;
        if (d == null) return const SizedBox.shrink();

        final double? hit = d.hitPct;
        final double? base = d.baselinePct;
        final Color hitColor = hit == null || base == null
            ? Colors.white
            : !d.enoughForVerdict
                ? AppColors.gold
                : hit > base
                    ? AppColors.bullish
                    : AppColors.bearish;

        String pct(double? v, {bool sign = true}) =>
            v == null ? '—' : '${sign && v > 0 ? '+' : ''}${v.toStringAsFixed(1)}%';

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => context.push(RoutePaths.directionRecord),
            borderRadius: BorderRadius.circular(20),
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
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
                  const SizedBox(height: 4),
                  Text(
                    d.graded == 0
                        ? 'Direction calls since Dec 17 · none graded yet'
                        : 'Direction calls since Dec 17 · ${d.graded} graded${d.open > 0 ? ' · ${d.open} open' : ''}',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.60), fontSize: 11, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _Stat(
                          label: 'HIT RATE',
                          value: hit == null ? '—' : '${hit.toStringAsFixed(0)}%',
                          sub: base == null ? 'baseline —' : 'baseline ${base.toStringAsFixed(0)}%',
                          color: hitColor,
                        ),
                      ),
                      Expanded(
                        child: _Stat(
                          label: 'AVG MOVE FOR',
                          value: pct(d.avgBestPct),
                          sub: 'best in window',
                          color: AppColors.bullish,
                        ),
                      ),
                      Expanded(
                        child: _Stat(
                          label: 'AVG AGAINST',
                          value: d.avgWorstPct == null ? '—' : '-${d.avgWorstPct!.toStringAsFixed(1)}%',
                          sub: 'worst in window',
                          color: AppColors.bearish,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    d.graded == 0 ? 'Calls are graded when their window ends' : d.verdict,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: d.enoughForVerdict ? hitColor : Colors.white.withValues(alpha: 0.70),
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (d.best != null && d.graded > 1) ...<Widget>[
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        _Extreme(call: d.best!, good: true),
                        if (d.worst != null) const SizedBox(width: 18),
                        if (d.worst != null) _Extreme(call: d.worst!, good: false),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  const Text(
                    'See every call ›',
                    style: TextStyle(color: AppColors.gold, fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      orElse: () => const SizedBox.shrink(),
    );
  }
}

class _Extreme extends StatelessWidget {
  const _Extreme({required this.call, required this.good});
  final DeskCall call;
  final bool good;

  @override
  Widget build(BuildContext context) {
    final double v = call.calledWayPct ?? 0;
    final Color color = good ? AppColors.bullish : AppColors.bearish;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(good ? Icons.arrow_upward : Icons.arrow_downward, size: 13, color: color),
        const SizedBox(width: 4),
        Text(
          '${good ? 'Best' : 'Worst'} ${call.symbol} ${v > 0 ? '+' : ''}${v.toStringAsFixed(1)}%',
          style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.sub, required this.color});

  final String label;
  final String value;
  final String sub;
  final Color color;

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
        Text(value, textAlign: TextAlign.center, style: AppTypography.mono(size: 20, weight: FontWeight.w900, color: color)),
        const SizedBox(height: 2),
        Text(sub, textAlign: TextAlign.center, style: TextStyle(color: Colors.white.withValues(alpha: 0.45), fontSize: 10)),
      ],
    );
  }
}
