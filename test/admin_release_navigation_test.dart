import 'package:boyce_armory/core/providers/auth_state_provider.dart';
import 'package:boyce_armory/core/routing/route_paths.dart';
import 'package:boyce_armory/features/chat/presentation/providers/chat_providers.dart';
import 'package:boyce_armory/features/profile/presentation/screens/changelog_screen.dart';
import 'package:boyce_armory/shared/layouts/app_shell.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

GoRouter _router() => GoRouter(
  initialLocation: RoutePaths.home,
  routes: [
    ShellRoute(
      builder: (_, __, child) => AppShell(child: child),
      routes: [
        for (final p in [
          RoutePaths.home,
          RoutePaths.scanner,
          RoutePaths.chat,
          RoutePaths.profile,
        ])
          GoRoute(path: p, builder: (_, __) => const Text('Customer screen')),
      ],
    ),
    GoRoute(
      path: RoutePaths.adminDashboard,
      builder: (_, __) =>
          const Scaffold(body: Text('Admin destination reached')),
    ),
  ],
);

void main() {
  testWidgets('admin phone uses inline destination and no floating overlay', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = _router();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isAdminProvider.overrideWithValue(true),
          chatTotalUnreadProvider.overrideWithValue(0),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();
    expect(find.text('Admin destination reached'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('non-admin phone retains four customer destinations', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = _router();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isAdminProvider.overrideWithValue(false),
          chatTotalUnreadProvider.overrideWithValue(0),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(NavigationDestination), findsNWidgets(4));
    expect(find.text('Admin'), findsNothing);
  });
  testWidgets(
    'changelog shows latest version first and does not claim SS public',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ChangelogScreen()));
      expect(find.text('v2.7.2'), findsOneWidget);
      expect(
        find.textContaining('SS checklist preview is restricted'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
