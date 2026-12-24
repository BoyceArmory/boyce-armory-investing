import 'package:boyce_armory/core/providers/auth_state_provider.dart';
import 'package:boyce_armory/features/admin/presentation/providers/live_scanner_providers.dart';
import 'package:boyce_armory/features/admin/presentation/widgets/live_scanner_ops_tab.dart';
import 'package:boyce_armory/features/scanner/presentation/providers/outlook_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final now = DateTime.utc(2026, 12, 23, 17); // noon ET
  test('transport and generic document updates cannot substitute for validated reads', () {
    final data = {
      'lastAt': now.toIso8601String(),
      'updatedAt': now.toIso8601String(),
    };
    expect(opsTimestamp(data['lastProductionAt'], now), isNull);
    expect(opsReadAt(data, '30', now), isNull);
    expect(opsPulseAt(data, now), isNull);
    expect(productionFeedState(null, now), ProductionFeedState.delayed);
    expect(
      productionFeedState(now.subtract(const Duration(minutes: 91)), now),
      ProductionFeedState.delayed,
    );
    expect(
      productionFeedState(now.subtract(const Duration(minutes: 90)), now),
      ProductionFeedState.recent,
    );
  });
  test(
    'session grace, holiday, early close, and future/invalid timestamps',
    () {
      expect(
        productionFeedState(null, DateTime.utc(2026, 12, 23, 15)),
        ProductionFeedState.awaiting,
      );
      expect(
        productionFeedState(null, DateTime.utc(2026, 12, 25, 17)),
        ProductionFeedState.closed,
      );
      expect(
        productionFeedState(null, DateTime.utc(2026, 12, 24, 18)),
        ProductionFeedState.closed,
      );
      expect(
        opsTimestamp(
          now.add(const Duration(seconds: 1)).toIso8601String(),
          now,
        ),
        isNull,
      );
      expect(opsTimestamp('bad', now), isNull);
      expect(opsTimestamp('2026-12-23', now), isNull);
      expect(opsTimestamp(now.toIso8601String(), now), now);
      expect(
        opsRecent(
          now.add(const Duration(seconds: 1)),
          now,
          const Duration(minutes: 10),
        ),
        false,
      );
    },
  );
  test('unverified data is distinct from a verified missing document', () {
    expect(verifiedOpsValue<OpsDocument>(const AsyncData(null)), isNull);
    expect(verifiedOpsValue<OpsDocument>(const AsyncLoading()), isNull);
    expect(verifiedOpsValue<OpsDocument>(const AsyncData({})), isEmpty);
    expect(opsWatchlist({}), kDefaultWatchlist);
    expect(
      opsWatchlist({
        'symbols': ['SPY', 'SPY', 'QQQ'],
      }),
      ['SPY', 'QQQ'],
    );
  });
  testWidgets(
    'admin sees verified transport without a false production green',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            isAdminProvider.overrideWithValue(true),
            outlookClockProvider.overrideWith((ref) => Stream.value(now)),
            opsConfigProvider.overrideWith(
              (ref, name) => Stream.value(
                name == 'webhook_heartbeat'
                    ? {'lastAt': now.toIso8601String()}
                    : name == 'watchlist'
                    ? {
                        'symbols': ['SPY'],
                      }
                    : <String, dynamic>{},
              ),
            ),
            opsCollectionProvider.overrideWith(
              (ref, name) => Stream.value(<String, OpsDocument>{}),
            ),
          ],
          child: const MaterialApp(home: Scaffold(body: LiveScannerOpsTab())),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Check feed — over 90 min'), findsOneWidget);
      expect(find.text('No valid timestamp'), findsWidgets);
      expect(find.text('Recent validated delivery'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('non-admin dashboard is blocked', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [isAdminProvider.overrideWithValue(false)],
        child: const MaterialApp(home: Scaffold(body: LiveScannerOpsTab())),
      ),
    );
    expect(find.text('Scanner operations'), findsNothing);
  });
}
