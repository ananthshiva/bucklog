import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/budgets/budgets_screen.dart';
import '../features/history/history_screen.dart';
import '../features/history/payment_detail_screen.dart';
import '../features/home/home_screen.dart';
import '../features/insights/insights_screen.dart';
import '../features/pay/paid_screen.dart';
import '../features/pay/payment_screen.dart';
import '../features/pay/scan_screen.dart';
import '../features/pending/pending_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/settings/backup_screen.dart';
import '../features/settings/privacy_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/split/split_bill_screen.dart';
import '../features/split/split_screen.dart';
import 'routes.dart';
import 'shell.dart';

/// Root navigator key, for snack-bar actions and sheets that outlive a screen.
final rootNavigatorKey = GlobalKey<NavigatorState>();

int? _int(String? s) => s == null ? null : int.tryParse(s);

GoRouter buildRouter({String initialLocation = Routes.home}) => GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: initialLocation,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.history,
              builder: (_, s) => HistoryScreen(
                tagId: _int(s.uri.queryParameters['tag']),
                merchantKey: s.uri.queryParameters['merchant'],
                focusSearch: s.uri.queryParameters['search'] == '1',
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: Routes.insights, builder: (_, _) => const InsightsScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: Routes.settings, builder: (_, _) => const SettingsScreen()),
          ],
        ),
      ],
    ),
    GoRoute(
      path: Routes.scan,
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (_, s) => MaterialPage(
        fullscreenDialog: true,
        child: ScanScreen(
          purpose: s.extra is ScanPurpose ? s.extra! as ScanPurpose : ScanPurpose.pay,
          payBack: s.extra is PayBack ? s.extra! as PayBack : null,
          openGallery: s.uri.queryParameters['gallery'] == '1',
        ),
      ),
    ),
    GoRoute(
      path: Routes.pay,
      parentNavigatorKey: rootNavigatorKey,
      redirect: (_, s) => s.extra is PaymentScreenArgs ? null : Routes.home,
      builder: (_, s) => PaymentScreen(args: s.extra! as PaymentScreenArgs),
    ),
    GoRoute(
      path: '/paid/:id',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, s) => PaidScreen(paymentId: int.parse(s.pathParameters['id']!)),
    ),
    GoRoute(
      path: Routes.record,
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (_, _) => const MaterialPage(
        fullscreenDialog: true,
        child: PaymentScreen(args: PaymentScreenArgs.record()),
      ),
    ),
    GoRoute(
      path: '/payment/:id',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, s) => PaymentDetailScreen(paymentId: int.parse(s.pathParameters['id']!)),
      routes: [
        GoRoute(
          path: 'edit',
          parentNavigatorKey: rootNavigatorKey,
          pageBuilder: (_, s) => MaterialPage(
            fullscreenDialog: true,
            child: PaymentScreen(
              args: PaymentScreenArgs.edit(int.parse(s.pathParameters['id']!)),
            ),
          ),
        ),
      ],
    ),
    GoRoute(
      path: Routes.pending,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const PendingScreen(),
    ),
    GoRoute(
      path: Routes.budgets,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const BudgetsScreen(),
    ),
    GoRoute(
      path: Routes.privacy,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const PrivacyScreen(),
    ),
    GoRoute(
      path: Routes.backup,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const BackupScreen(),
    ),
    GoRoute(
      path: Routes.welcome,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const OnboardingScreen(),
    ),
    GoRoute(
      path: Routes.splitNew,
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, s) => SplitScreen(paymentId: _int(s.uri.queryParameters['payment'])),
    ),
    GoRoute(
      path: '/splits/:id',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, s) => SplitBillScreen(billId: int.parse(s.pathParameters['id']!)),
    ),
  ],
);
