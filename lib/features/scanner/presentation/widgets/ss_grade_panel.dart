import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/auth_state_provider.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/ticker_logo.dart';
import '../providers/outlook_providers.dart';

const ssSymbols = ['AAPL', 'AVGO', 'COHR', 'MSFT', 'NVDA', 'PLTR', 'TSLA', 'AMD', 'AMZN', 'META', 'NFLX', 'GOOGL', 'JPM', 'XOM', 'CAT', 'V', 'HD', 'UNH', 'UBER', 'COIN'];
const ssGates = {
  'market': 'Market alignment',
  'trend': 'EMA trend',
  'momentum': 'RSI momentum',
  'volume': 'Relative volume',
  'relativeStrength': 'Sector strength',
  'openingRange': 'Opening range',
};

// Null is not a verified setting (offline, logged out, or not admin).
bool? ssPushOptIn(Map<String, dynamic>? data, bool isFromCache) =>
    isFromCache ? null : data?['enabled'] == true;

final ssPushOptInProvider = StreamProvider.autoDispose<bool?>((ref) {
  if (!ref.watch(isAdminProvider) || ref.watch(currentFirebaseUserProvider) == null) {
    return Stream<bool?>.value(null);
  }
  return FirebaseFirestore.instance.collection('system_config').doc('ss_grade_notifications')
      .snapshots(includeMetadataChanges: true)
      .map((doc) => ssPushOptIn(doc.data(), doc.metadata.isFromCache || doc.metadata.hasPendingWrites));
});

// Explicit, fresh activation from the existing admin-only setting. Missing,
// denied, cached, or pending-write configuration keeps this tab hidden.
bool ssPilotEnabled(Map<String, dynamic>? data, bool isFromCache,
    bool hasPendingWrites) =>
    !isFromCache && !hasPendingWrites && data?['visibility'] == 'admin';

/// Dec 26 2026: only server-confirmed snapshots change the answer. Cached or
/// pending-write snapshots (Firestore re-syncs on a flaky connection every
/// few seconds) used to map to false, which hid the SS tab and reset the
/// Scanner to Day. Now they are skipped and the last confirmed value stays.
/// The tab still needs a fresh server snapshot before it first appears.
/// Each event is (data, isFromCache, hasPendingWrites).
Stream<bool> ssConfirmedVisibility(
        Stream<(Map<String, dynamic>?, bool, bool)> snapshots) =>
    snapshots
        .where((s) => !s.$2 && !s.$3)
        .map((s) => ssPilotEnabled(s.$1, false, false))
        .distinct();

final ssPilotEnabledProvider = StreamProvider.autoDispose<bool>((ref) {
  if (!ref.watch(isAdminProvider) ||
      ref.watch(currentFirebaseUserProvider) == null) {
    return Stream<bool>.value(false);
  }
  return ssConfirmedVisibility(FirebaseFirestore.instance
      .collection('system_config')
      .doc('ss_grade')
      .snapshots(includeMetadataChanges: true)
      .map((doc) => (doc.data(), doc.metadata.isFromCache, doc.metadata.hasPendingWrites)));
});

final canSeeSSProvider = Provider.autoDispose<bool>((ref) {
  return ref.watch(isAdminProvider) &&
      ref.watch(currentFirebaseUserProvider) != null &&
      ref.watch(ssPilotEnabledProvider).valueOrNull == true;
});
final ssChecklistsProvider =
    StreamProvider.autoDispose<Map<String, Map<String, dynamic>>>((ref) {
  if (!ref.watch(canSeeSSProvider)) return Stream<Map<String, Map<String, dynamic>>>.value({});
  return FirebaseFirestore.instance.collection('ss_grade_checklists')
      .snapshots(includeMetadataChanges: true)
      // Skip cached snapshots instead of emptying the panel on every re-sync;
      // the last server data stays until fresh server data replaces it.
      .where((s) => !s.metadata.isFromCache)
      .map((s) => <String, Map<String, dynamic>>{
            for (final doc in s.docs)
              if (ssSymbols.contains(doc.id)) doc.id: doc.data(),
          });
});

bool ssFresh(Map<String, dynamic> data, DateTime now) {
  final barAt = data['barAt'];
  final expiresAt = data['expiresAt'];
  final ms = now.millisecondsSinceEpoch;
  return barAt is num && expiresAt is num && barAt <= ms + 15000 &&
      expiresAt == barAt + 600000 && ms < expiresAt;
}
int ssFreshCount(Map<String, Map<String, dynamic>> data, DateTime now) =>
    ssSymbols.where((symbol) => ssFresh(data[symbol] ?? const {}, now)).length;

bool? ssGate(Map<String, dynamic> data, String direction, String key) {
  final dynamic checks = data[direction];
  final dynamic val = checks is Map ? checks[key] : null;
  return val is bool ? val : null;
}
int ssCount(Map<String, dynamic> data, String direction) =>
    ssGates.keys.where((g) => ssGate(data, direction, g) == true).length;
String? ssActiveDirection(Map<String, dynamic> data, DateTime now) {
  if (!ssFresh(data, now) || data['phase'] != 'ready' || data['grade'] != 'SS') return null;
  final up = ssCount(data, 'up') == 6;
  final down = ssCount(data, 'down') == 6;
  if (up == down) return null;
  final expected = up ? 'UP' : 'DOWN';
  return data['direction'] == expected ? expected : null;
}

class SSGradePanel extends ConsumerWidget {
  const SSGradePanel({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(canSeeSSProvider)) return const SizedBox.shrink();
    final now = ref.watch(outlookClockProvider).asData?.value ?? DateTime.now();
    final snapshots = ref.watch(ssChecklistsProvider);
    return RefreshIndicator(
      color: AppColors.gold,
      onRefresh: () async => ref.invalidate(ssChecklistsProvider),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          if (ref.watch(isAdminProvider)) ...[
            const Text('SS visibility: Admin only', style: TextStyle(color: AppColors.gold)),
            const _SSPushControl(),
            if (snapshots.asData != null)
              Text('${ssFreshCount(snapshots.asData!.value, now)}/${ssSymbols.length} recent reads • freshness only, not an outage verdict',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          ],
          const Text('Opening range • Confirmed 5-minute candles',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          const SizedBox(height: 4),
          const Text('SS requires all six checks. Research only; indicator agreement is not a probability.',
              style: TextStyle(color: AppColors.textTertiary, fontSize: 12)),
          if (snapshots.hasError)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Text('Checklist feed unavailable. Pull to retry.',
                  style: TextStyle(color: AppColors.warning)),
            ),
          if (snapshots.isLoading) const LinearProgressIndicator(color: AppColors.gold),
          const SizedBox(height: 10),
          const SSConfirmationLessonCard(),
          const SizedBox(height: 12),
          for (final symbol in ssSymbols)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SSChecklistCard(
                symbol: symbol, data: snapshots.asData?.value[symbol] ?? const {}, now: now,
              ),
            ),
        ],
      ),
    );
  }
}

/// A shortcut to the static lesson; it never reads pilot data or changes access.
class SSConfirmationLessonCard extends StatelessWidget {
  const SSConfirmationLessonCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      color: AppColors.graphite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.gold),
      ),
      child: ListTile(
        leading: const Icon(Icons.school_outlined, color: AppColors.gold),
        title: const Text(
          'Learn: The Six Confirmations',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: const Text(
          'What each check means and how SS is graded',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        trailing: const Icon(Icons.chevron_right, color: AppColors.gold),
        onTap: () => context.push(
          RoutePaths.lessonsLessonFor('technicals', 'ss-six-confirmations'),
        ),
      ),
    );
  }
}

class _SSPushControl extends ConsumerStatefulWidget {
  const _SSPushControl();
  @override
  ConsumerState<_SSPushControl> createState() => _SSPushControlState();
}
class _SSPushControlState extends ConsumerState<_SSPushControl> {
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(isAdminProvider)) return const SizedBox.shrink();
    final setting = ref.watch(ssPushOptInProvider);
    final enabled = setting.asData?.value;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Expanded(child: Text('Private SS trigger alerts', style: TextStyle(
          color: AppColors.textPrimary, fontWeight: FontWeight.w700))),
        Switch(value: enabled == true,
          activeThumbColor: AppColors.gold,
          onChanged: enabled == null || _saving ? null : _save),
      ]),
      Text(enabled == null ? 'Notification setting unavailable'
          : enabled ? 'Opted in • requires server enablement and approved device'
          : 'Off • no SS notifications requested',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
    ]);
  }

  Future<void> _save(bool next) async {
    if (_saving || !ref.read(isAdminProvider)) return;
    final uid = ref.read(currentFirebaseUserProvider)?.uid;
    if (uid == null) return;
    setState(() => _saving = true);
    try {
      await FirebaseFirestore.instance.collection('system_config').doc('ss_grade_notifications').set({
        'enabled': next, 'updatedAt': FieldValue.serverTimestamp(), 'updatedBy': uid,
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not update SS notifications.')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class SSChecklistCard extends StatelessWidget {
  const SSChecklistCard({super.key, required this.symbol, required this.data, required this.now});
  final String symbol;
  final Map<String, dynamic> data;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final fresh = ssFresh(data, now);
    final direction = ssActiveDirection(data, now);
    final phase = data['phase'];
    final status = data.isEmpty ? 'Awaiting data'
        : !fresh ? 'Last read • not live'
        : phase == 'closed' ? 'Session ended'
        : phase == 'opening' ? 'Building opening range'
        : phase != 'ready' ? 'Data incomplete'
        : 'Confirmed 5m read';
    final color = direction == 'UP' ? AppColors.bullish
        : direction == 'DOWN' ? AppColors.bearish : AppColors.gold;
    final barAt = data['barAt'];
    final last = data['lastTrigger'];
    String fmt(Object? ms) {
      if (ms is! num) return '—';
      final time = DateTime.fromMillisecondsSinceEpoch(ms.toInt()).toLocal();
      final l = MaterialLocalizations.of(context);
      return '${l.formatShortDate(time)} ${l.formatTimeOfDay(TimeOfDay.fromDateTime(time))}';
    }
    Widget cell(bool? value) {
      final known = fresh ? value : null;
      return SizedBox(width: 50, child: Icon(
        known == true ? Icons.check_circle
            : known == false ? Icons.cancel_outlined : Icons.remove_circle_outline,
        size: 20, color: known == true ? AppColors.bullish
            : known == false ? AppColors.bearish : AppColors.textTertiary,
        semanticLabel: known == true ? 'Met' : known == false ? 'Not met' : 'Unknown'));
    }
    return Container(
      decoration: BoxDecoration(
        color: AppColors.graphite, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: direction != null ? color : AppColors.steel),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          TickerLogo(symbol: symbol, size: 32, borderRadius: 8),
          const SizedBox(width: 10),
          Expanded(child: Text(symbol, style: const TextStyle(
            color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800))),
          Text(direction == null ? 'NO SS' : 'SS • $direction',
            style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 6),
        Text('$status${barAt == null ? '' : ' • ${fmt(barAt)} local'}',
          style: TextStyle(color: fresh ? AppColors.textSecondary : AppColors.warning, fontSize: 12)),
        const Divider(color: AppColors.steel),
        Row(children: [
          const Expanded(child: Text('Confirmation', style: TextStyle(color: AppColors.textSecondary))),
          SizedBox(width: 50, child: Text(fresh ? 'UP\n${ssCount(data, 'up')}/6' : 'UP\n—',
            textAlign: TextAlign.center, style: const TextStyle(color: AppColors.bullish, fontWeight: FontWeight.bold, fontSize: 12))),
          SizedBox(width: 50, child: Text(fresh ? 'DOWN\n${ssCount(data, 'down')}/6' : 'DOWN\n—',
            textAlign: TextAlign.center, style: const TextStyle(color: AppColors.bearish, fontWeight: FontWeight.bold, fontSize: 12))),
        ]),
        for (final gate in ssGates.entries)
          Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(children: [
            Expanded(child: Text(gate.value, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13))),
            cell(ssGate(data, 'up', gate.key)),
            cell(ssGate(data, 'down', gate.key)),
          ])),
        if (last is Map && (last['direction'] == 'UP' || last['direction'] == 'DOWN')) ...[
          const Divider(color: AppColors.steel),
          Text('Last SS: ${last['direction']} • ${fmt(last['barAt'])} local',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        ],
      ]),
    );
  }
}
