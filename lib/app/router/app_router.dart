import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_state.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/otp_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/cart/presentation/cart_screen.dart';
import '../../features/checkout/presentation/checkout_screen.dart';
import '../../features/checkout/presentation/order_confirmation_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/orders/presentation/order_detail_screen.dart';
import '../../features/orders/presentation/orders_screen.dart';
import '../../features/products/presentation/product_detail_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/profile/presentation/settings_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/stores/presentation/store_detail_screen.dart';
import '../../features/stores/presentation/stores_screen.dart';
import '../../features/tracking/presentation/tracking_screen.dart';
import 'main_shell.dart';
import 'page_transitions.dart';

const _publicRoutes = {'/onboarding', '/login', '/register', '/verify-otp'};

String? _redirect(Ref ref, GoRouterState state) {
  final session = ref.read(sessionProvider);
  final seen = ref.read(onboardingSeenProvider);
  final loc = state.matchedLocation;
  return switch (session) {
    SessionStatus.unknown => loc == '/splash' ? null : '/splash',
    SessionStatus.unauthenticated => !seen
        ? (loc == '/onboarding' ? null : '/onboarding')
        : (_publicRoutes.contains(loc) ? null : '/login'),
    SessionStatus.authenticated ||
    SessionStatus.guest =>
      (loc == '/splash' || _publicRoutes.contains(loc)) ? '/home' : null,
  };
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.onDispose(refresh.dispose);
  ref.listen(sessionProvider, (_, __) => refresh.value++);
  ref.listen(onboardingSeenProvider, (_, __) => refresh.value++);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) => _redirect(ref, state),
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (_, s) =>
            appPage(key: s.pageKey, child: const SplashScreen()),
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (_, s) =>
            appPage(key: s.pageKey, child: const OnboardingScreen()),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (_, s) =>
            appPage(key: s.pageKey, child: const LoginScreen()),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (_, s) =>
            appPage(key: s.pageKey, child: const RegisterScreen()),
      ),
      GoRoute(
        path: '/verify-otp',
        pageBuilder: (_, s) => appPage(
          key: s.pageKey,
          child: OtpScreen(email: s.uri.queryParameters['email'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/store/:id',
        pageBuilder: (_, s) => appPage(
          key: s.pageKey,
          child: StoreDetailScreen(storeId: s.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/product/:id',
        pageBuilder: (_, s) => appPage(
          key: s.pageKey,
          child: ProductDetailScreen(productId: s.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/checkout',
        pageBuilder: (_, s) =>
            appPage(key: s.pageKey, child: const CheckoutScreen()),
      ),
      GoRoute(
        path: '/order-confirmation/:id',
        pageBuilder: (_, s) => appPage(
          key: s.pageKey,
          child: OrderConfirmationScreen(orderId: s.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/order/:id',
        pageBuilder: (_, s) => appPage(
          key: s.pageKey,
          child: OrderDetailScreen(orderId: s.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/tracking/:id',
        pageBuilder: (_, s) => appPage(
          key: s.pageKey,
          child: TrackingScreen(orderId: s.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/settings',
        pageBuilder: (_, s) =>
            appPage(key: s.pageKey, child: const SettingsScreen()),
      ),
      GoRoute(
        path: '/notifications',
        pageBuilder: (_, s) =>
            appPage(key: s.pageKey, child: const NotificationsScreen()),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/home', builder: (_, __) => const HomeScreen())
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/stores', builder: (_, __) => const StoresScreen())
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/cart', builder: (_, __) => const CartScreen())
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/orders', builder: (_, __) => const OrdersScreen())
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen())
          ]),
        ],
      ),
    ],
  );
});
