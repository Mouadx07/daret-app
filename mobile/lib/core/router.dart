import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/auth_controller.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/darets/contributions_screen.dart';
import '../features/darets/create_daret_screen.dart';
import '../features/darets/daret_detail_screen.dart';
import '../features/darets/darets_list_screen.dart';
import '../features/darets/edit_daret_screen.dart';
import '../features/darets/join_daret_screen.dart';
import '../features/darets/members_management_screen.dart';
import '../features/darets/order_screen.dart';
import '../features/darets/pay_screen.dart';
import '../features/darets/receipt_screen.dart';
import '../features/darets/share_code_screen.dart';
import '../features/darets/verify_receipt_screen.dart';
import '../features/home/dashboard_screen.dart';
import '../features/home/home_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/profile/admin_screen.dart';
import '../features/profile/profile_screen.dart';
import '../shared/scaffold_with_nav.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final status = ValueNotifier<AuthStatus>(ref.read(authControllerProvider).status);
  ref.listen<AuthState>(authControllerProvider, (_, next) => status.value = next.status);

  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: status,
    redirect: (context, state) {
      final s = ref.read(authControllerProvider).status;
      final loc = state.matchedLocation;
      final isAuthPage = loc == '/login' || loc == '/register';
      if (s == AuthStatus.unknown) return loc == '/splash' ? null : '/splash';
      if (s == AuthStatus.unauthenticated) return isAuthPage ? null : '/login';
      if (loc == '/splash' || isAuthPage) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const _Splash()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      ShellRoute(
        builder: (context, state, child) =>
            ScaffoldWithNav(location: state.matchedLocation, child: child),
        routes: [
          GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
          GoRoute(path: '/dashboard', builder: (_, __) => const DashboardScreen()),
          GoRoute(path: '/notifications', builder: (_, __) => const NotificationsScreen()),
          GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
        ],
      ),
      GoRoute(path: '/darets', builder: (_, __) => const DaretsListScreen()),
      GoRoute(path: '/darets/new', builder: (_, __) => const CreateDaretScreen()),
      GoRoute(path: '/darets/join', builder: (_, __) => const JoinDaretScreen()),
      GoRoute(
        path: '/darets/share/:id',
        builder: (_, s) => ShareCodeScreen(daretId: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/darets/:id',
        builder: (_, s) => DaretDetailScreen(id: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/darets/:id/edit',
        builder: (_, s) => EditDaretScreen(daretId: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/darets/:id/members',
        builder: (_, s) => MembersManagementScreen(daretId: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/darets/:id/order',
        builder: (_, s) => OrderScreen(daretId: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/pay',
        builder: (_, s) {
          final args = s.extra as PayArgs;
          return PayScreen(args: args);
        },
      ),
      GoRoute(
        path: '/receipt/verify',
        builder: (_, __) => const VerifyReceiptScreen(),
      ),
      GoRoute(
        path: '/receipt/:id',
        builder: (_, s) => ReceiptScreen(contributionId: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(path: '/contributions', builder: (_, __) => const ContributionsScreen()),
      GoRoute(path: '/admin', builder: (_, __) => const AdminScreen()),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    status.dispose();
  });
  return router;
});

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}
