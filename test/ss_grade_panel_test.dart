import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:boyce_armory/features/scanner/presentation/widgets/ss_grade_panel.dart';

void main() {
  final now = DateTime.utc(2026, 12, 21, 15, 0);
  final at = now.millisecondsSinceEpoch;
  Map<String, dynamic> snapshot() => {
    'barAt': at, 'expiresAt': at + 600000,
    'phase': 'ready', 'grade': 'SS', 'direction': 'UP',
    'up': {for (final gate in ssGates.keys) gate: true},
    'down': {for (final gate in ssGates.keys) gate: gate == 'volume'},
  };
  test('every condition is required; missing is unknown', () {
    final data = snapshot();
    expect(ssCount(data, 'up'), 6);
    expect(ssActiveDirection(data, now), 'UP');
    (data['up'] as Map).remove('volume');
    expect(ssGate(data, 'up', 'volume'), isNull);
    expect(ssCount(data, 'up'), 5);
    expect(ssActiveDirection(data, now), isNull);
  });
  test('old, expired, opening and contradictory grades never appear active', () {
    final data = snapshot();
    expect(ssActiveDirection(data, now.add(const Duration(minutes: 10))), isNull);
    data['phase'] = 'opening';
    expect(ssActiveDirection(data, now), isNull);
    data['phase'] = 'ready';
    data['direction'] = 'DOWN';
    expect(ssActiveDirection(data, now), isNull);
  });
  test('freshness count only includes recent allowed symbols', () {
    final data = <String, Map<String, dynamic>>{
      'NVDA': snapshot(), 'AAPL': {...snapshot(), 'expiresAt': at},
      'UNKNOWN': snapshot(),
    };
    expect(ssFreshCount(data, now), 1);
    expect(ssFreshCount(data, now.add(const Duration(minutes: 10))), 0);
  });
  test('SS notification opt-in defaults off and ignores cached settings', () {
    expect(ssPushOptIn(null, false), false);
    expect(ssPushOptIn({'enabled': true}, false), true);
    expect(ssPushOptIn({'enabled': 'true'}, false), false);
    expect(ssPushOptIn({'enabled': true}, true), isNull);
  });
  test('SS tab requires explicitly activated, server-confirmed admin visibility', () {
    expect(ssPilotEnabled(null, false, false), false);
    expect(ssPilotEnabled({'visibility': 'public'}, false, false), false);
    expect(ssPilotEnabled({'visibility': 'admin'}, true, false), false);
    expect(ssPilotEnabled({'visibility': 'admin'}, false, true), false);
    expect(ssPilotEnabled({'visibility': 'admin'}, false, false), true);
  });
  testWidgets('SS card renders confirmations and expires safely',
      (WidgetTester tester) async {
    Future<void> show(DateTime time) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: SSChecklistCard(
          symbol: 'NVDA', data: snapshot(), now: time,
        )),
      ));
      await tester.pumpAndSettle();
    }
    await show(now);
    expect(find.text('SS • UP'), findsOneWidget);
    expect(find.text('UP\n6/6'), findsOneWidget);
    for (final label in ssGates.values) {
      expect(find.text(label), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
    await show(now.add(const Duration(minutes: 10)));
    expect(find.text('NO SS'), findsOneWidget);
    expect(find.text('UP\n—'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  test('SS tab stays put through cache and pending-write re-syncs', () async {
    const admin = {'visibility': 'admin'};
    final out = await ssConfirmedVisibility(Stream.fromIterable([
      (admin, true, false), // cached first: not shown yet
      (admin, false, false), // server confirms: shown
      (admin, true, false), // re-sync from cache: ignored
      (admin, false, true), // pending write: ignored
      (admin, false, false), // server again: no duplicate event
      (<String, dynamic>{'visibility': 'public'}, false, false), // really turned off
      (admin, true, false), // cached admin after that: still hidden
    ])).toList();
    expect(out, [true, false]);
  });
  test('SS tab never appears from cached data alone', () async {
    final out = await ssConfirmedVisibility(Stream.fromIterable([
      (<String, dynamic>{'visibility': 'admin'}, true, false),
      (<String, dynamic>{'visibility': 'admin'}, false, true),
    ])).toList();
    expect(out, isEmpty);
  });
  test('twenty permanent pilot symbols', () {
    expect(ssSymbols, ['AAPL', 'AVGO', 'COHR', 'MSFT', 'NVDA', 'PLTR', 'TSLA', 'AMD', 'AMZN', 'META', 'NFLX', 'GOOGL', 'JPM', 'XOM', 'CAT', 'V', 'HD', 'UNH', 'UBER', 'COIN']);
  });
}
