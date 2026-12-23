import 'package:boyce_armory/core/theme/app_colors.dart';
import 'package:boyce_armory/shared/widgets/premium_card.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
// The probe deliberately uses the old package to verify third-party compatibility.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;

void main() {
  testWidgets('modern shell retains theme and legacy chart renders',
      (WidgetTester tester) async {
    var taps = 0;
    Color? legacyPrimary;
    Color? modernPrimary;
    bool legacyLocalizationsAvailable = false;
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData.dark().copyWith(
        colorScheme: const ColorScheme.dark(primary: AppColors.gold),
      ),
      builder: (BuildContext context, Widget? child) {
        // ignore: deprecated_member_use
        return MaterialUiCompatibilityBridge(child: child!);
      },
      home: Scaffold(
        body: Builder(builder: (BuildContext context) {
          legacyPrimary = legacy.Theme.of(context).colorScheme.primary;
          modernPrimary = Theme.of(context).colorScheme.primary;
          legacyLocalizationsAvailable =
              legacy.MaterialLocalizations.of(context).okButtonLabel.isNotEmpty;
          return Column(children: <Widget>[
            PremiumCard(
              onTap: () => taps++,
              child: const Text('Scanner card'),
            ),
            SizedBox(
              height: 160,
              width: 300,
              child: LineChart(LineChartData(
                lineBarsData: <LineChartBarData>[
                  LineChartBarData(spots: const <FlSpot>[
                    FlSpot(0, 1), FlSpot(1, 2), FlSpot(2, 1.5),
                  ]),
                ],
              )),
            ),
          ]);
        }),
      ),
    ));
    await tester.pumpAndSettle();
    expect(modernPrimary, AppColors.gold);
    expect(legacyPrimary, AppColors.gold);
    expect(legacyLocalizationsAvailable, isTrue);
    expect(find.byType(LineChart), findsOneWidget);
    await tester.tap(find.text('Scanner card'));
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });
}
