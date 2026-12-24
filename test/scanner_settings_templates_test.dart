import 'package:boyce_armory/core/providers/auth_state_provider.dart';
import 'package:boyce_armory/core/models/ticker_outlook_model.dart';
import 'package:boyce_armory/features/admin/data/admin_repository.dart';
import 'package:boyce_armory/features/admin/data/push_template_repository.dart';
import 'package:boyce_armory/features/admin/presentation/providers/admin_providers.dart';
import 'package:boyce_armory/features/admin/presentation/providers/live_scanner_providers.dart';
import 'package:boyce_armory/features/admin/presentation/screens/push_template_screen.dart';
import 'package:boyce_armory/features/admin/presentation/widgets/push_tab.dart';
import 'package:boyce_armory/features/scanner/data/scanner_settings_repository.dart';
import 'package:boyce_armory/features/scanner/presentation/screens/scanner_settings_screen.dart';
import 'package:boyce_armory/features/scanner/presentation/providers/outlook_providers.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _User implements User {
  @override
  String get uid => 'admin-test';
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _NoSendRepo implements AdminRepository {
  int sends = 0;
  @override
  Future<Map<String, dynamic>> listDeviceTokens() async => {
    'activeCount': 3,
    'total': 3,
    'rows': [],
  };
  @override
  Future<Map<String, dynamic>> sendTestPush() async {
    sends++;
    return {};
  }

  @override
  Future<Map<String, dynamic>> announce({
    required String title,
    required String body,
    String? deepLink,
    bool force = false,
  }) async {
    sends++;
    return {};
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  test('watchlist validates rather than silently filtering', () {
    expect(parseScannerWatchlist('spy, qqq\nBRK.B'), ['SPY', 'QQQ', 'BRK.B']);
    for (final input in [
      '',
      'SPY,SPY',
      'SPY,#QQQ',
      List.generate(61, (i) => 'A$i').join(','),
    ]) {
      expect(() => parseScannerWatchlist(input), throwsFormatException);
    }
    expect(scannerEditorSymbols({}), kDefaultWatchlist);
    expect(scannerHasOverride({}), false);
    final delta = WatchlistChange(['SPY', 'QQQ'], ['QQQ', 'NVDA']);
    expect(delta.added, ['NVDA']);
    expect(delta.removed, ['SPY']);
    expect(
      sameScannerConfig(
        {
          'symbols': ['SPY'],
          'updatedAt': 'a',
        },
        {
          'symbols': ['SPY'],
          'updatedAt': 'a',
        },
      ),
      true,
    );
    expect(
      sameScannerConfig(
        {
          'symbols': ['SPY'],
          'updatedAt': 'a',
        },
        {
          'symbols': ['SPY'],
          'updatedAt': 'b',
        },
      ),
      false,
    );
  });
  test(
    'saved overrides omit removed historical cards and retain new placeholders',
    () {
      final old = TickerOutlook.fromMap('AAPL', {'symbol': 'AAPL', 'rank': 0});
      final observed = TickerOutlook.fromMap('SPY', {
        'symbol': 'SPY',
        'rank': 1,
      });
      final explicit = applyScannerWatchlist([old, observed], ['SPY', 'QQQ']);
      expect(explicit.map((o) => o.symbol).toSet(), {'SPY', 'QQQ'});
      expect(
        applyScannerWatchlist([old, observed], []).map((o) => o.symbol),
        contains('AAPL'),
      );
      expect(() => parseScannerWatchlist('SPY9'), throwsFormatException);
    },
  );
  test('template bounds and private draft shape', () {
    expect(const PushTemplateCopy('Title', 'Message').error, isNull);
    expect(const PushTemplateCopy('', 'Message').error, isNotNull);
    expect(PushTemplateCopy('x' * 61, 'Message').error, isNotNull);
    expect(PushTemplateCopy('Title', 'x' * 201).error, isNotNull);
    expect(PushTemplateRecord.parse(null)!.revision, 0);
    expect(
      PushTemplateRecord.parse({'revision': 1, 'title': 7, 'body': 'x'}),
      isNull,
    );
  });
  testWidgets('scanner settings deny nonadmins', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [isAdminProvider.overrideWithValue(false)],
        child: const MaterialApp(home: ScannerSettingsScreen()),
      ),
    );
    expect(find.text('Administrator access required.'), findsOneWidget);
  });
  testWidgets('watchlist changes show delta and cancellation does not write', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isAdminProvider.overrideWithValue(true),
          currentFirebaseUserProvider.overrideWithValue(_User()),
          opsConfigProvider.overrideWith(
            (ref, name) => Stream.value(
              name == 'watchlist'
                  ? {
                      'symbols': ['SPY', 'QQQ'],
                    }
                  : <String, dynamic>{},
            ),
          ),
        ],
        child: const MaterialApp(home: ScannerSettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'QQQ,NVDA');
    await tester.tap(find.text('Review changes'));
    await tester.pumpAndSettle();
    expect(find.text('Added: NVDA'), findsOneWidget);
    expect(find.text('Removed: SPY'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Save production watchlist?'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('unverified settings cannot be edited', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isAdminProvider.overrideWithValue(true),
          opsConfigProvider.overrideWith((ref, name) => Stream.value(null)),
        ],
        child: const MaterialApp(home: ScannerSettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Awaiting server confirmation'), findsNWidgets(2));
    expect(find.text('Review changes'), findsNothing);
    expect(find.text('Allow premium'), findsNothing);
  });
  testWidgets('template preview returns only copy to composer', (tester) async {
    PushTemplateCopy? result;
    const record = PushTemplateRecord(
      1,
      PushTemplateCopy('Saved title', 'Saved message'),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isAdminProvider.overrideWithValue(true),
          pushTemplateProvider.overrideWith(
            (ref, slot) => Stream.value(record),
          ),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  result = await Navigator.of(context).push<PushTemplateCopy>(
                    MaterialPageRoute(
                      builder: (_) =>
                          const PushTemplateScreen(activeDevices: 3),
                    ),
                  );
                },
                child: const Text('Open templates'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open templates'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('General announcement'));
    await tester.pumpAndSettle();
    expect(find.text('Notification preview'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Use in composer'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Use in composer'));
    await tester.pumpAndSettle();
    expect(result?.title, 'Saved title');
    expect(result?.body, 'Saved message');
  });
  testWidgets('broadcast test requires confirmation and cancel sends nothing', (
    tester,
  ) async {
    final repo = _NoSendRepo();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isAdminProvider.overrideWithValue(true),
          adminRepositoryProvider.overrideWithValue(repo),
        ],
        child: const MaterialApp(home: Scaffold(body: PushTab())),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Broadcast test push'));
    await tester.pumpAndSettle();
    expect(find.text('Broadcast test push?'), findsOneWidget);
    expect(repo.sends, 0);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repo.sends, 0);
  });
}
