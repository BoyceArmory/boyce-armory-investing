import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/ticker_outlook_model.dart';
import '../../../../core/providers/auth_state_provider.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../scanner/presentation/providers/outlook_providers.dart';
import '../../../scanner/presentation/screens/scanner_settings_screen.dart';
import '../../../scanner/presentation/widgets/ss_grade_panel.dart';
import '../providers/live_scanner_providers.dart';

class LiveScannerOpsTab extends ConsumerWidget {
  const LiveScannerOpsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(isAdminProvider)) return const SizedBox.shrink();
    final now = ref.watch(outlookClockProvider).asData?.value ?? DateTime.now();
    final heartbeat = ref.watch(opsConfigProvider('webhook_heartbeat'));
    final watch = ref.watch(opsConfigProvider('watchlist'));
    final visibility = ref.watch(opsConfigProvider('outlook'));
    final outlooks = ref.watch(opsCollectionProvider('ticker_outlooks'));
    final ssConfig = ref.watch(opsConfigProvider('ss_grade'));
    final ss = ref.watch(opsCollectionProvider('ss_grade_checklists'));
    final optIn = ref.watch(opsConfigProvider('ss_grade_notifications'));
    final h = verifiedOpsValue(heartbeat);
    final prod = opsTimestamp(h?['lastProductionAt'], now);
    final transport = opsTimestamp(h?['lastAt'], now);
    final state = productionFeedState(prod, now);
    final watchConfig = verifiedOpsValue(watch);
    final symbols = watchConfig == null ? null : opsWatchlist(watchConfig);
    final data = verifiedOpsValue(outlooks);
    final ssData = verifiedOpsValue(ss);
    final pilot = verifiedOpsValue(ssConfig);
    final pushes = verifiedOpsValue(optIn);
    final outlookAccess = verifiedOpsValue(visibility);
    final canCount = symbols != null && data != null;
    final thirty = canCount
        ? symbols
              .where(
                (s) => opsRecent(
                  opsReadAt(data[s] ?? {}, '30', now),
                  now,
                  const Duration(minutes: 45),
                ),
              )
              .length
        : null;
    final pulse = canCount
        ? symbols
              .where(
                (s) => opsRecent(
                  opsPulseAt(data[s] ?? {}, now),
                  now,
                  const Duration(minutes: 10),
                ),
              )
              .length
        : null;
    int? recorded(String key) => canCount
        ? symbols
              .where(
                (s) =>
                    opsTimestamp(opsNested(data[s]?[key], 'since'), now) !=
                    null,
              )
              .length
        : null;
    String count(int? n) =>
        n == null ? 'Unverified' : '$n / ${symbols!.length}';

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(opsConfigProvider);
        ref.invalidate(opsCollectionProvider);
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Text(
            'Scanner operations',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            marketOpenAt(now)
                ? 'Regular market session open'
                : 'Regular market session closed',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          _section('TradingView delivery', [
            _line(
              'Production Outlook / Pulse',
              h == null
                  ? _unverified(heartbeat)
                  : switch (state) {
                      ProductionFeedState.closed => 'Market closed',
                      ProductionFeedState.awaiting => 'Awaiting session data',
                      ProductionFeedState.recent => 'Recent validated delivery',
                      ProductionFeedState.delayed => 'Check feed — over 90 min',
                    },
              color: h != null && state == ProductionFeedState.delayed
                  ? AppColors.warning
                  : AppColors.textPrimary,
            ),
            _line(
              'Last validated delivery',
              h == null ? _unverified(heartbeat) : _stamp(prod),
            ),
            _line(
              'Last general webhook',
              h == null ? _unverified(heartbeat) : _stamp(transport),
            ),
            const Text(
              'General traffic can include research and legacy alerts. Recent production delivery does not confirm every ticker.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ]),
          _section('Production scanner', [
            _line(
              'Access',
              outlookAccess == null
                  ? _unverified(visibility)
                  : outlookAccess['visibility'] == 'all'
                  ? 'Premium + admin'
                  : 'Admin only',
            ),
            _line('Day trend recorded', count(recorded('day'))),
            _line('Swing trend recorded', count(recorded('week'))),
            _line('30m outlook ≤45 min old', count(thirty)),
            _line('Pulse ≤10 min old', count(pulse)),
            const Text(
              'Trend counts include historical reads; recent counts use their own timestamps, not document updates. These are not trade call counts.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            if (!canCount)
              Text(
                'Watchlist: ${symbols == null ? _unverified(watch) : 'Verified'} · Outlook: ${data == null ? _unverified(outlooks) : 'Verified'}',
                style: const TextStyle(color: AppColors.warning, fontSize: 12),
              ),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton(
                  onPressed: () => ScannerSettingsScreen.open(context),
                  child: const Text('Scanner settings'),
                ),
                OutlinedButton(
                  onPressed: () => context.go(RoutePaths.scanner),
                  child: const Text('Open Scanner'),
                ),
                OutlinedButton(
                  onPressed: () => context.push(RoutePaths.directionRecord),
                  child: const Text('Track Record'),
                ),
              ],
            ),
          ]),
          _section('SS Day pilot', [
            _line(
              'Preview',
              pilot == null
                  ? _unverified(ssConfig)
                  : pilot['visibility'] == 'admin'
                  ? 'Admin only'
                  : 'Not enabled',
            ),
            _line(
              'Fresh checklist cards',
              ssData == null
                  ? _unverified(ss)
                  : '${ssFreshCount(ssData, now)} / ${ssSymbols.length}',
            ),
            _line(
              'Current six-point SS matches',
              ssData == null
                  ? _unverified(ss)
                  : '${ssSymbols.where((s) => ssActiveDirection(ssData[s] ?? {}, now) != null).length}',
            ),
            _line(
              'Admin push preference',
              pushes == null
                  ? _unverified(optIn)
                  : pushes['enabled'] == true
                  ? 'Opted in'
                  : 'Off',
            ),
            const Text(
              'Preview and push preference do not establish backend deployment or notification delivery. Empty or expired checklists are not proof that no setups occurred.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ]),
          if (canCount)
            _section('Ticker feed timestamps (ET)', [
              for (final s in symbols)
                _line(
                  s,
                  '30m ${_stamp(opsReadAt(data[s] ?? {}, '30', now))}\nPulse ${_stamp(opsPulseAt(data[s] ?? {}, now))}',
                ),
            ]),
        ],
      ),
    );
  }

  static String _stamp(DateTime? t) => t == null
      ? 'No valid timestamp'
      : '${DateFormat('MMM d HH:mm').format(nyTime(t))} ET';

  static String _unverified(AsyncValue<Object?> value) => value.hasError
      ? 'Unavailable / check permissions'
      : 'Awaiting server confirmation';

  static Widget _section(String title, List<Widget> children) => Card(
    color: AppColors.carbon,
    margin: const EdgeInsets.only(bottom: 12),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.gold,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    ),
  );

  static Widget _line(
    String key,
    String value, {
    Color color = AppColors.textPrimary,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            key,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}
