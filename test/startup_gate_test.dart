import 'dart:async';

import 'package:boyce_armory/core/startup/startup_gate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const Widget _readyApp = MaterialApp(
  home: Scaffold(body: Text('Ready to trade')),
);

void main() {
  testWidgets('first frame renders while initialization is pending',
      (WidgetTester tester) async {
    final Completer<void> startup = Completer<void>();
    await tester.pumpWidget(StartupGate(
      initialize: () => startup.future,
      child: _readyApp,
    ));
    expect(find.text('BOYCE ARMORY'), findsOneWidget);
    expect(find.text('Ready to trade'), findsNothing);

    startup.complete();
    await tester.pumpAndSettle();
    expect(find.text('Ready to trade'), findsOneWidget);
  });

  testWidgets('startup failure can be retried without mounting real app early',
      (WidgetTester tester) async {
    int attempts = 0;
    int errors = 0;
    await tester.pumpWidget(StartupGate(
      initialize: () async {
        attempts++;
        if (attempts == 1) throw StateError('test bootstrap failure');
      },
      onError: (_, __) => errors++,
      child: _readyApp,
    ));
    await tester.pumpAndSettle();
    expect(errors, 1);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Ready to trade'), findsNothing);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(attempts, 2);
    expect(find.text('Ready to trade'), findsOneWidget);
  });

  testWidgets('failure of the error reporter does not block recovery',
      (WidgetTester tester) async {
    await tester.pumpWidget(StartupGate(
      initialize: () async => throw StateError('bootstrap'),
      onError: (_, __) => throw StateError('reporter'),
      child: _readyApp,
    ));
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
