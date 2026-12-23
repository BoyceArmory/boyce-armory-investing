import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_state_provider.dart';
import '../services/analytics_service.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/admin/presentation/screens/admin_notifications_screen.dart';
import '../../features/support/presentation/screens/support_ticket_screen.dart';
import '../../features/alerts/presentation/screens/alert_detail_screen.dart';
import '../../features/alerts/presentation/screens/premarket_screen.dart';
import '../../features/profile/presentation/screens/changelog_screen.dart';
import '../../features/profile/presentation/screens/settings_screen.dart';
import '../../features/home/presentation/screens/news_screen.dart';
import '../../features/admin/presentation/screens/backtest_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/sign_in_screen.dart';
import '../../features/auth/presentation/screens/sign_up_screen.dart';
import '../../features/chart/presentation/screens/ticker_chart_screen.dart';
import '../../features/onboarding/presentation/screens/enable_notifications_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/chat/presentation/screens/chat_home_screen.dart';
import '../../features/chat/presentation/screens/chat_room_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/lessons/presentation/screens/lesson_detail_screen.dart';
import '../../features/lessons/presentation/screens/lesson_section_screen.dart';
import '../../features/lessons/presentation/screens/lessons_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/performance/presentation/screens/performance_screen.dart';
import '../../features/performance/presentation/screens/scanner_track_record_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/scanner/presentation/screens/scanner_detail_screen.dart';
import '../../features/scanner/presentation/screens/outlook_detail_screen.dart';
import '../../features/performance/presentation/screens/direction_track_record_screen.dart';
import '../../features/scanner/presentation/screens/scanner_screen.dart';
import '../../features/trades/presentation/screens/trades_screen.dart';
import '../../shared/layouts/app_shell.dart';
import 'route_paths.dart';

/// Single source of truth for navigation. Listens to auth state so the router
/// reroutes automatically when the user signs in/out or their role changes.
final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((Ref ref) {
  final _RouterRefreshNotifier notifier = _RouterRefreshNotifier(ref);
  ref.onDispose(notifier.dispose);

  return GoRouter(
    initialLocation: RoutePaths.splash,
    debugLogDiagnostics: false,
    refreshListenable: notifier,
    // Firebase Analytics observer logs `screen_view` events automatically
    // for every push/pop. Lets us measure which screens get traffic
    // without manually instrumenting every nav call.
    observers: <NavigatorObserver>[AnalyticsService.observer],
    redirect: (BuildContext context, GoRouterState state) {
      final bool bootstrapping = ref.read(authBootstrappingProvider);
      final bool signedIn =
          ref.read(currentFirebaseUserProvider) != null;
      final bool isAdmin = ref.read(isAdminProvider);
      final String location = state.matchedLocation;

      // While auth is still resolving, stay on splash.
      if (bootstrapping) {
        return location == RoutePaths.splash ? null : RoutePaths.splash;
      }

      final bool inAuthFlow = location == RoutePaths.signIn ||
          location == RoutePaths.signUp ||
          location == RoutePaths.forgotPassword;

      if (!signedIn) {
        if (inAuthFlow) return null;
        return RoutePaths.signIn;
      }

      // Signed in - bounce off splash + auth screens to home.
      if (location == RoutePaths.splash || inAuthFlow) {
        return RoutePaths.home;
      }

      // Guard admin routes.
      if (location.startsWith(RoutePaths.adminDashboard) && !isAdmin) {
        return RoutePaths.home;
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: RoutePaths.splash,
        builder: (BuildContext c, GoRouterState s) => const SplashScreen(),
      ),
      GoRoute(
        path: RoutePaths.signIn,
        builder: (BuildContext c, GoRouterState s) => const SignInScreen(),
      ),
      GoRoute(
        path: RoutePaths.signUp,
        builder: (BuildContext c, GoRouterState s) => const SignUpScreen(),
      ),
      GoRoute(
        path: RoutePaths.forgotPassword,
        builder: (BuildContext c, GoRouterState s) =>
            const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: RoutePaths.enableNotifications,
        builder: (BuildContext c, GoRouterState s) =>
            const EnableNotificationsScreen(),
      ),
      GoRoute(
        path: RoutePaths.chart,
        name: RoutePaths.chartName,
        builder: (BuildContext c, GoRouterState s) {
          final String symbol =
              s.pathParameters['symbol']?.toUpperCase() ?? '';
          double? parse(String? v) => v == null ? null : double.tryParse(v);
          return TickerChartScreen(
            symbol: symbol,
            alertPrice: parse(s.uri.queryParameters['alertPrice']),
            stopPrice: parse(s.uri.queryParameters['stopPrice']),
            targetPrice: parse(s.uri.queryParameters['targetPrice']),
          );
        },
      ),

      // Detail routes live outside the shell so they can use full-screen layouts.
      GoRoute(
        path: RoutePaths.alertDetail,
        name: RoutePaths.alertDetailName,
        builder: (BuildContext c, GoRouterState s) =>
            AlertDetailScreen(alertId: s.pathParameters['alertId']!),
      ),
      GoRoute(
        path: RoutePaths.scannerDetail,
        name: RoutePaths.scannerDetailName,
        builder: (BuildContext c, GoRouterState s) =>
            ScannerDetailScreen(scannerId: s.pathParameters['scannerId']!),
      ),
      GoRoute(
        path: RoutePaths.outlookDetail,
        name: RoutePaths.outlookDetailName,
        builder: (BuildContext c, GoRouterState s) =>
            OutlookDetailScreen(symbol: s.pathParameters['symbol']!),
      ),
      GoRoute(
        path: RoutePaths.directionRecord,
        name: RoutePaths.directionRecordName,
        builder: (BuildContext c, GoRouterState s) => const DirectionTrackRecordScreen(),
      ),

      // Lesson section + lesson detail (full-screen).
      GoRoute(
        path: RoutePaths.lessonsSection,
        name: RoutePaths.lessonsSectionName,
        builder: (BuildContext c, GoRouterState s) => LessonSectionScreen(
          sectionId: s.pathParameters['sectionId']!,
        ),
      ),
      GoRoute(
        path: RoutePaths.lessonsLesson,
        name: RoutePaths.lessonsLessonName,
        builder: (BuildContext c, GoRouterState s) => LessonDetailScreen(
          sectionId: s.pathParameters['sectionId']!,
          lessonId: s.pathParameters['lessonId']!,
        ),
      ),

      // Chat room (full-screen).
      GoRoute(
        path: RoutePaths.chatRoom,
        name: RoutePaths.chatRoomName,
        builder: (BuildContext c, GoRouterState s) =>
            ChatRoomScreen(roomId: s.pathParameters['roomId']!),
      ),

      // Admin route lives outside the customer shell.
      GoRoute(
        path: RoutePaths.adminDashboard,
        builder: (BuildContext c, GoRouterState s) =>
            const AdminDashboardScreen(),
      ),

      // Admin notifications inbox — must come after the parent /admin
      // route in this top-level list since GoRouter matches the first
      // pattern that fits. With distinct paths the ordering is moot, but
      // explicit registration here makes the intent clear.
      GoRoute(
        path: RoutePaths.adminNotifications,
        builder: (BuildContext c, GoRouterState s) =>
            const AdminNotificationsScreen(),
      ),

      // Support ticket (full-screen) — opened from Profile.
      GoRoute(
        path: RoutePaths.supportTicket,
        builder: (BuildContext c, GoRouterState s) =>
            const SupportTicketScreen(),
      ),

      // Customer shell with bottom navigation.
      ShellRoute(
        builder: (BuildContext c, GoRouterState s, Widget child) =>
            AppShell(child: child),
        routes: <RouteBase>[
          GoRoute(
            path: RoutePaths.home,
            builder: (BuildContext c, GoRouterState s) => const HomeScreen(),
          ),
          GoRoute(
            path: RoutePaths.premarket,
            builder: (BuildContext c, GoRouterState s) =>
                const PremarketScreen(),
          ),
          GoRoute(
            path: RoutePaths.settings,
            builder: (BuildContext c, GoRouterState s) =>
                const SettingsScreen(),
          ),
          GoRoute(
            path: RoutePaths.changelog,
            builder: (BuildContext c, GoRouterState s) =>
                const ChangelogScreen(),
          ),
          GoRoute(
            path: RoutePaths.news,
            builder: (BuildContext c, GoRouterState s) =>
                const NewsScreen(),
          ),
          GoRoute(
            path: RoutePaths.backtest,
            builder: (BuildContext c, GoRouterState s) =>
                const BacktestScreen(),
          ),
          GoRoute(
            path: RoutePaths.scanner,
            builder: (BuildContext c, GoRouterState s) =>
                const ScannerScreen(),
          ),
          GoRoute(
            path: RoutePaths.trades,
            builder: (BuildContext c, GoRouterState s) => const TradesScreen(),
          ),
          GoRoute(
            path: RoutePaths.chat,
            builder: (BuildContext c, GoRouterState s) =>
                const ChatHomeScreen(),
          ),
          GoRoute(
            path: RoutePaths.performance,
            builder: (BuildContext c, GoRouterState s) =>
                const PerformanceScreen(),
          ),
          GoRoute(
            path: RoutePaths.trackRecord,
            builder: (BuildContext c, GoRouterState s) =>
                const ScannerTrackRecordScreen(),
          ),
          GoRoute(
            path: RoutePaths.lessons,
            builder: (BuildContext c, GoRouterState s) =>
                const LessonsScreen(),
          ),
          GoRoute(
            path: RoutePaths.notifications,
            builder: (BuildContext c, GoRouterState s) =>
                const NotificationsScreen(),
          ),
          GoRoute(
            path: RoutePaths.profile,
            builder: (BuildContext c, GoRouterState s) =>
                const ProfileScreen(),
          ),
        ],
      ),
    ],
  );
});

/// Bridges Riverpod auth/role + bootstrap state changes -> GoRouter.refreshListenable.
///
/// Each listener uses the provider's *actual* value type so Riverpod attaches
/// the subscription correctly, and `fireImmediately: true` covers the race
/// where the provider transitions before we subscribe.
class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    _authSub = ref.listen<AsyncValue<User?>>(
      authStateProvider,
      (_, __) => notifyListeners(),
      fireImmediately: true,
    );
    _bootstrapSub = ref.listen<bool>(
      authBootstrappingProvider,
      (_, __) => notifyListeners(),
      fireImmediately: true,
    );
    _adminSub = ref.listen<bool>(
      isAdminProvider,
      (_, __) => notifyListeners(),
    );
  }

  late final ProviderSubscription<AsyncValue<User?>> _authSub;
  late final ProviderSubscription<bool> _bootstrapSub;
  late final ProviderSubscription<bool> _adminSub;

  @override
  void dispose() {
    _authSub.close();
    _bootstrapSub.close();
    _adminSub.close();
    super.dispose();
  }
}
