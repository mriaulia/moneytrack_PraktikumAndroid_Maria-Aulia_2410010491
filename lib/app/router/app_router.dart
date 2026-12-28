import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/accounts/presentation/account_form_screen.dart';
import '../../features/accounts/presentation/account_list_screen.dart';
import '../../features/categories/presentation/category_form_screen.dart';
import '../../features/categories/presentation/category_list_screen.dart';
import '../../features/categories/presentation/tag_management_screen.dart';
import '../../features/dashboard/presentation/home_screen.dart';
import '../../features/dashboard/presentation/placeholder_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/onboarding/presentation/welcome_screen.dart';
import '../../features/profile/presentation/auth_provider.dart';
import '../../features/profile/presentation/auth_state.dart';
import '../../features/profile/presentation/create_profile_screen.dart';
import '../../features/profile/presentation/pin_setup_screen.dart';
import '../../features/profile/presentation/pin_unlock_screen.dart';
import '../../features/settings/presentation/profile_screen.dart';
import '../../features/transactions/presentation/transaction_detail_screen.dart';
import '../../features/transactions/presentation/transaction_form_screen.dart';
import '../../features/transactions/presentation/transaction_list_screen.dart';
import '../../features/workspace/presentation/create_workspace_screen.dart';

class Routes {
  Routes._();

  static const String splash = '/splash';
  static const String welcome = '/welcome';
  static const String createProfile = '/onboarding/profile';
  static const String pinSetup = '/onboarding/pin-setup';
  static const String unlock = '/unlock';
  static const String createWorkspace = '/workspace/create';

  static const String home = '/home';
  static const String transactions = '/transactions';
  static const String transactionNew = '/transactions/new';
  static const String budget = '/budget';
  static const String reports = '/reports';
  static const String profile = '/profile';

  static const String accounts = '/accounts';
  static const String accountNew = '/accounts/new';
  static const String categories = '/categories';
  static const String categoryNew = '/categories/new';
  static const String tags = '/tags';
}

final routerProvider = Provider<GoRouter>((ref) {
  final authAsync = ref.watch(authStateProvider);
  final authState = authAsync.valueOrNull;

  return GoRouter(
    initialLocation: Routes.splash,
    redirect: (context, state) {
      final path = state.matchedLocation;

      if (authAsync.isLoading || authState == null || authState is AuthLoading) {
        return path == Routes.splash ? null : Routes.splash;
      }

      if (authState is AuthNeedsOnboarding) {
        final isOnboardingRoute = path == Routes.welcome ||
            path == Routes.createProfile ||
            path == Routes.pinSetup;
        return isOnboardingRoute ? null : Routes.welcome;
      }

      if (authState is AuthNeedsPin) {
        return path == Routes.unlock ? null : Routes.unlock;
      }

      if (authState is AuthNeedsWorkspace) {
        return path == Routes.createWorkspace ? null : Routes.createWorkspace;
      }

      // AuthReady
      final isAuthFlowRoute = path == Routes.splash ||
          path == Routes.welcome ||
          path == Routes.createProfile ||
          path == Routes.pinSetup ||
          path == Routes.unlock ||
          path == Routes.createWorkspace;
      if (isAuthFlowRoute) {
        return Routes.home;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: Routes.welcome,
        builder: (_, __) => const WelcomeScreen(),
      ),
      GoRoute(
        path: Routes.createProfile,
        builder: (_, __) => const CreateProfileScreen(),
      ),
      GoRoute(
        path: Routes.pinSetup,
        builder: (_, state) {
          final name = state.extra as String? ?? 'Pengguna';
          return PinSetupScreen(displayName: name);
        },
      ),
      GoRoute(
        path: Routes.unlock,
        builder: (_, __) => const PinUnlockScreen(),
      ),
      GoRoute(
        path: Routes.createWorkspace,
        builder: (_, __) => const CreateWorkspaceScreen(),
      ),
      GoRoute(
        path: Routes.accounts,
        builder: (_, __) => const AccountListScreen(),
        routes: [
          GoRoute(
            path: 'new',
            builder: (_, __) => const AccountFormScreen(),
          ),
          GoRoute(
            path: ':id/edit',
            builder: (_, state) =>
                AccountFormScreen(accountId: state.pathParameters['id']),
          ),
        ],
      ),
      GoRoute(
        path: Routes.categories,
        builder: (_, __) => const CategoryListScreen(),
        routes: [
          GoRoute(
            path: 'new',
            builder: (_, state) => CategoryFormScreen(
              initialType: state.uri.queryParameters['type'],
            ),
          ),
          GoRoute(
            path: ':id/edit',
            builder: (_, state) =>
                CategoryFormScreen(categoryId: state.pathParameters['id']),
          ),
        ],
      ),
      GoRoute(
        path: Routes.tags,
        builder: (_, __) => const TagManagementScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (_, __) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.transactions,
                builder: (_, __) => const TransactionListScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (_, state) => TransactionFormScreen(
                      refundFrom: state.uri.queryParameters['refundFrom'],
                    ),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (_, state) =>
                        TransactionDetailScreen(id: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.budget,
                builder: (_, __) => const PlaceholderScreen(
                  title: 'Anggaran',
                  icon: Icons.pie_chart,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.reports,
                builder: (_, __) => const PlaceholderScreen(
                  title: 'Laporan',
                  icon: Icons.bar_chart,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.profile,
                builder: (_, __) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({
    super.key,
    required this.navigationShell,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Transaksi',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'Anggaran',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Laporan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}