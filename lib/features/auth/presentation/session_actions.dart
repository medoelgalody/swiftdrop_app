import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/config/app_config.dart';
import '../../../app/providers.dart';
import '../../cart/presentation/cart_notifier.dart';
import '../../catalog/presentation/catalog_providers.dart';
import '../../notifications/presentation/notifications_providers.dart';
import '../../orders/presentation/order_providers.dart';
import '../../profile/presentation/profile_providers.dart';
import 'auth_state.dart';

/// Clears tokens and per-user state; the router then redirects to /login.
Future<void> performLogout(WidgetRef ref) async {
  final auth = ref.read(authRepositoryProvider);
  final cart = ref.read(cartProvider.notifier);
  final session = ref.read(sessionProvider.notifier);
  final isGuest = ref.read(guestModeProvider);
  if (!isGuest) await auth.logout();
  await ref.read(preferencesStoreProvider).setBool(guestSessionKey, false);
  ref.read(guestModeProvider.notifier).state = false;
  cart.clear();
  ref.invalidate(ordersProvider);
  ref.invalidate(profileProvider);
  session.set(SessionStatus.unauthenticated);
}

/// Leaves guest mode to open the login screen. Keeps the cart so the user can
/// sign in and continue where they left off.
Future<void> exitGuestForLogin(WidgetRef ref) async {
  await ref.read(preferencesStoreProvider).setBool(guestSessionKey, false);
  ref.read(guestModeProvider.notifier).state = false;
  ref.read(sessionProvider.notifier).set(SessionStatus.unauthenticated);
}

/// DEMO ONLY: restores the clean starting state (seed orders, no cart, logged
/// out, onboarding shown again) so every recording starts identically.
Future<void> resetDemo(WidgetRef ref) async {
  if (!AppConfig.useMock) return;
  final backend = ref.read(mockBackendProvider);
  final auth = ref.read(authRepositoryProvider);
  final cart = ref.read(cartProvider.notifier);
  final query = ref.read(storeQueryProvider.notifier);
  final category = ref.read(storeCategoryProvider.notifier);
  final onboarding = ref.read(onboardingSeenProvider.notifier);
  final session = ref.read(sessionProvider.notifier);

  backend.reset();
  await ref.read(settingsProvider.notifier).reset();
  await ref.read(notificationsProvider.notifier).reset();
  await ref.read(profileStoreProvider).clearAll();
  await ref.read(profilePhotoStoreProvider).clearAll();
  cart.clear();
  query.state = '';
  category.state = null;
  await auth.logout();
  await ref.read(preferencesStoreProvider).setBool(guestSessionKey, false);
  ref.read(guestModeProvider.notifier).state = false;
  ref.invalidate(ordersProvider);
  ref.invalidate(profileProvider);
  ref.invalidate(profilePhotoProvider);
  onboarding.state = false;
  session.set(SessionStatus.unauthenticated);
}
