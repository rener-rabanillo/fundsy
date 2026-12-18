import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/app/drawer/app_drawer.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/core/layouts/main_app_layout.dart';
import 'package:fundsy/core/layouts/tablet_app_layout.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';
import 'package:fundsy/features/accounts/presentation/pages/account_details.dart';
import 'package:fundsy/features/accounts/presentation/pages/account_form.dart';
import 'package:fundsy/features/accounts/presentation/pages/accounts_screen.dart';
import 'package:fundsy/features/statement_import/presentation/pages/statement_review_screen.dart';
import 'package:fundsy/features/auth/presentation/pages/forgot_password_screen.dart';
import 'package:fundsy/features/auth/presentation/pages/login_form.dart';
import 'package:fundsy/features/auth/presentation/pages/verify_code_screen.dart';
import 'package:fundsy/features/auth/presentation/pages/onboarding_screen.dart';
import 'package:fundsy/features/auth/presentation/pages/sign_up_form.dart';
import 'package:fundsy/features/auth/presentation/providers/auth_providers.dart';
import 'package:fundsy/features/budgets/presentation/pages/budget_details.dart';
import 'package:fundsy/features/plan/presentation/pages/budget_form.dart';
import 'package:fundsy/features/calendar/presentation/pages/calendar_screen.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/presentation/pages/categories_screen.dart';
import 'package:fundsy/features/categories/presentation/pages/category_form.dart';
import 'package:fundsy/features/chat/presentation/pages/chat_screen.dart';
import 'package:fundsy/features/goals/presentation/pages/goal_details.dart';
import 'package:fundsy/features/goals/presentation/pages/goal_form.dart';
import 'package:fundsy/features/home/presentation/pages/home_screen.dart';
import 'package:fundsy/features/notifications/presentation/pages/notifications_screen.dart';
import 'package:fundsy/features/notifications/presentation/widgets/notifications_button.dart';
import 'package:fundsy/features/plan/presentation/pages/plan_screen.dart';
import 'package:fundsy/features/plan/presentation/widgets/plan_widgets.dart';
import 'package:fundsy/features/reports/domain/entities/report_period.dart';
import 'package:fundsy/features/reports/presentation/pages/most_spent_categories_screen.dart';
import 'package:fundsy/features/risk_analysis/presentation/pages/risk_analysis_screen.dart';
import 'package:fundsy/features/scheduled_transactions/presentation/pages/scheduled_transaction_details.dart';
import 'package:fundsy/features/scheduled_transactions/presentation/pages/scheduled_transactions_screen.dart';
import 'package:fundsy/features/search/presentation/pages/search_screen.dart';
import 'package:fundsy/features/search/presentation/widgets/search_button.dart';
import 'package:fundsy/features/preferences/presentation/pages/preferences_screen.dart';
import 'package:fundsy/features/privacy/presentation/pages/privacy_policy_screen.dart';
import 'package:fundsy/features/profile/presentation/pages/profile_screen.dart';
import 'package:fundsy/features/security/presentation/pages/access_logs_screen.dart';
import 'package:fundsy/features/security/presentation/pages/security_screen.dart';
import 'package:fundsy/features/transactions/presentation/pages/transaction_details.dart';
import 'package:fundsy/features/transactions/presentation/pages/transaction_form.dart';
import 'package:fundsy/features/transactions/presentation/routing/transaction_prefill.dart';
import 'package:fundsy/features/receipts/presentation/pages/receipt_camera_screen.dart';
import 'package:fundsy/features/transactions/presentation/pages/transactions_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Routes reachable while signed out. Signed-in users are sent from these to
/// Home, and signed-out users are sent from everything else to onboarding.
const _authPaths = {'/', '/signup', '/login', '/verify', '/forgot-password'};

/// The auth routes that stay open while the session is expired, so the user
/// can log in again from inside the app (or reset a forgotten password).
const _reauthPaths = {'/login', '/verify', '/forgot-password'};

/// Routes open whether or not the user is signed in: the Privacy Policy is
/// linked from the sign-up form and from the drawer.
const _publicPaths = {'/privacy-policy'};

/// A `YYYY-MM` query parameter, or null when it's missing or malformed.
YearMonth? _parseMonth(String? value) {
  if (value == null) return null;
  try {
    return YearMonth.parse(value);
  } on FormatException {
    return null;
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  // Bridges the auth state to go_router so redirects re-run when it changes,
  // without rebuilding the router (which would reset navigation).
  final isSignedIn = ValueNotifier<bool>(ref.read(authControllerProvider));
  ref.listen<bool>(authControllerProvider, (_, next) => isSignedIn.value = next);

  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: isSignedIn.value ? '/home' : '/',
    refreshListenable: isSignedIn,
    redirect: (context, state) {
      final location = state.matchedLocation;
      if (_publicPaths.contains(location)) return null;
      final onAuthPath = _authPaths.contains(location);
      if (!isSignedIn.value) return onAuthPath ? null : '/';
      if (!onAuthPath) return null;
      final reauthenticating = ref.read(sessionExpiredProvider) && _reauthPaths.contains(location);
      return reauthenticating ? null : '/home';
    },
    routes: [
      GoRoute(path: '/', name: 'onboarding', builder: (context, state) => const OnboardingScreen()),
      GoRoute(path: '/signup', name: 'signup', builder: (context, state) => const SignUpForm()),
      GoRoute(path: '/login', name: 'login', builder: (context, state) => const LoginForm()),
      GoRoute(
        path: '/forgot-password',
        name: 'forgot-password',
        builder: (context, state) => ForgotPasswordScreen(initialEmail: state.uri.queryParameters['email']),
      ),
      GoRoute(
        path: '/verify',
        name: 'verify-code',
        redirect: (context, state) => challengeFromQuery(state.uri.queryParameters) == null ? '/login' : null,
        builder: (context, state) => VerifyCodeScreen(challenge: challengeFromQuery(state.uri.queryParameters)!),
      ),
      GoRoute(
        path: '/categories',
        name: 'categories',
        builder: (context, state) => const CategoriesScreen(),
        routes: [
          GoRoute(
            path: 'new',
            name: 'new-category',
            builder: (context, state) {
              final query = state.uri.queryParameters;
              final type = CategoryType.values.asNameMap()[query['type']];
              // `lockType=true` (sent only by the Plan tab's Budgets list) disables the other type.
              return CategoryForm(
                null,
                initialType: type ?? CategoryType.expense,
                lockType: type != null && query['lockType'] == 'true',
              );
            },
          ),
          GoRoute(
            path: ':id/edit',
            name: 'edit-category',
            builder: (context, state) => EditCategoryLoader(categoryId: state.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(path: '/calendar', name: 'calendar', builder: (context, state) => const CalendarScreen()),
      GoRoute(path: '/risk-analysis', name: 'risk-analysis', builder: (context, state) => const RiskAnalysisScreen()),
      GoRoute(path: '/chat', name: 'chat', builder: (context, state) => const ChatScreen()),
      // The drawer's screens.
      GoRoute(path: '/profile', name: 'profile', builder: (context, state) => const ProfileScreen()),
      GoRoute(path: '/preferences', name: 'preferences', builder: (context, state) => const PreferencesScreen()),
      GoRoute(
        path: '/security',
        name: 'security',
        builder: (context, state) => const SecurityScreen(),
        routes: [
          GoRoute(path: 'access-logs', name: 'access-logs', builder: (context, state) => const AccessLogsScreen()),
        ],
      ),
      GoRoute(
        path: '/privacy-policy',
        name: 'privacy-policy',
        builder: (context, state) => const PrivacyPolicyScreen(),
      ),
      GoRoute(path: '/notifications', name: 'notifications', builder: (context, state) => const NotificationsScreen()),
      GoRoute(path: '/search', name: 'search', builder: (context, state) => const SearchScreen()),
      GoRoute(
        path: '/scheduled-transactions',
        name: 'scheduled-transactions',
        builder: (context, state) => const ScheduledTransactionsScreen(),
        routes: [
          GoRoute(
            path: ':id',
            name: 'scheduled-transaction-details',
            builder: (context, state) => ScheduledTransactionDetails(id: state.pathParameters['id']!),
            routes: [
              GoRoute(
                path: 'edit',
                name: 'edit-scheduled-transaction',
                builder: (context, state) => EditScheduledTransactionLoader(id: state.pathParameters['id']!),
              ),
            ],
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          // Every tab but Plan shows the notifications button (with its
          // count) and search. Plan's month stepper replaces them.
          List<Widget> actionsFor(int index) => switch (index) {
            2 => const [PlanMonthStepper()],
            _ => [const NotificationsButton(), const SearchButton()],
          };
          // Phones get the bottom navigation bar; tablets (600 wide or more)
          // the navigation rail on the side.
          return ResponsiveLayoutBuilder(
            phone: (context) =>
                MainAppLayout(navigationShell: navigationShell, drawer: const AppDrawer(), actionsFor: actionsFor),
            tablet: (context) =>
                TabletAppLayout(navigationShell: navigationShell, drawer: const AppDrawer(), actionsFor: actionsFor),
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                name: 'home',
                builder: (context, state) => const HomeScreen(),
                routes: [
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: 'most-spent-categories',
                    name: 'most-spent-categories',
                    builder: (context, state) => MostSpentCategoriesScreen(
                      initialPeriod:
                          ReportPeriod.values.asNameMap()[state.uri.queryParameters['period']] ?? ReportPeriod.month,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/accounts',
                name: 'accounts',
                builder: (context, state) => const AccountsScreen(),
                routes: [
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: 'new',
                    name: 'new-account',
                    builder: (context, state) => const AccountForm(null),
                  ),
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: ':id',
                    name: 'account-details',
                    builder: (context, state) => AccountDetails(accountId: state.pathParameters['id']!),
                    routes: [
                      GoRoute(
                        parentNavigatorKey: _rootNavigatorKey,
                        path: 'edit',
                        name: 'edit-account',
                        builder: (context, state) => EditAccountLoader(accountId: state.pathParameters['id']!),
                      ),
                      GoRoute(
                        parentNavigatorKey: _rootNavigatorKey,
                        path: 'import',
                        name: 'import-statement',
                        builder: (context, state) => StatementReviewScreen(accountId: state.pathParameters['id']!),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/plan',
                name: 'plan',
                builder: (context, state) => const PlanScreen(),
                routes: [
                  // Before `budgets/:id`, so `new` isn't read as an id.
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: 'budgets/new',
                    name: 'new-budget',
                    builder: (context, state) => BudgetForm(
                      month: _parseMonth(state.uri.queryParameters['month']) ?? YearMonth.fromDateTime(DateTime.now()),
                    ),
                  ),
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: 'budgets/:id',
                    name: 'budget-details',
                    builder: (context, state) => BudgetDetails(
                      categoryId: state.pathParameters['id']!,
                      month: _parseMonth(state.uri.queryParameters['month']),
                    ),
                  ),
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: 'goals/new',
                    name: 'new-goal',
                    builder: (context, state) => const GoalForm(null),
                  ),
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: 'goals/:id',
                    name: 'goal-details',
                    builder: (context, state) => GoalDetails(goalId: state.pathParameters['id']!),
                    routes: [
                      GoRoute(
                        parentNavigatorKey: _rootNavigatorKey,
                        path: 'edit',
                        name: 'edit-goal',
                        builder: (context, state) => EditGoalLoader(goalId: state.pathParameters['id']!),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/transactions',
                name: 'transactions',
                builder: (context, state) =>
                    const ResponsiveCenter(maxWidth: ContentWidth.tab, child: TransactionsScreen()),
                routes: [
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: 'new',
                    name: 'new-transaction',
                    builder: (context, state) =>
                        TransactionForm(null, prefill: TransactionPrefill.fromQuery(state.uri.queryParameters)),
                    routes: [
                      GoRoute(
                        parentNavigatorKey: _rootNavigatorKey,
                        path: 'scan',
                        name: 'scan-receipt',
                        builder: (context, state) => const ReceiptCameraScreen(),
                      ),
                    ],
                  ),
                  GoRoute(
                    parentNavigatorKey: _rootNavigatorKey,
                    path: ':id',
                    name: 'transaction-details',
                    builder: (context, state) => TransactionDetails(transactionId: state.pathParameters['id']!),
                    routes: [
                      GoRoute(
                        parentNavigatorKey: _rootNavigatorKey,
                        path: 'edit',
                        name: 'edit-transaction',
                        builder: (context, state) => EditTransactionLoader(transactionId: state.pathParameters['id']!),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    isSignedIn.dispose();
  });
  return router;
});
