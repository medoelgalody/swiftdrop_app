import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/config/app_config.dart';
import '../../../app/providers.dart';
import '../../../core/api/dio_client.dart';
import '../../../core/auth/token_storage.dart';
import '../../../core/firebase/firebase_bootstrap.dart';
import '../data/auth_api.dart';
import '../data/firebase_auth_repository.dart';
import '../data/mock_auth_repository.dart';
import '../domain/auth_repository.dart';

enum SessionStatus { unknown, authenticated, guest, unauthenticated }

/// SharedPreferences key for the persisted guest session.
const guestSessionKey = 'session.guest';

/// Token storage is always in-memory for this build (no platform keystore).
final tokenStorageProvider = Provider<TokenStorage>(
  (_) => InMemoryTokenStorage(),
);

class SessionNotifier extends StateNotifier<SessionStatus> {
  SessionNotifier() : super(SessionStatus.unknown);
  void set(SessionStatus s) => state = s;
}

final sessionProvider = StateNotifierProvider<SessionNotifier, SessionStatus>(
    (_) => SessionNotifier());

/// In-memory only. TODO(real mode): persist (e.g. shared_preferences) so
/// onboarding is shown once per install.
final onboardingSeenProvider = StateProvider<bool>((_) => false);

final splashDelayProvider =
    Provider<Duration>((_) => const Duration(milliseconds: 1600));

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final storage = ref.watch(tokenStorageProvider);
  if (AppConfig.useMock) {
    // No Dio is created in demo mode, so no network request can be made.
    return MockAuthRepository(ref.watch(mockBackendProvider), storage);
  }
  if (AppConfig.useFirebaseAuth && FirebaseBootstrap.initialized) {
    return FirebaseAuthRepository();
  }
  final dio = buildDio(
    storage: storage,
    onSessionExpired: () =>
        ref.read(sessionProvider.notifier).set(SessionStatus.unauthenticated),
  );
  return AuthApi(dio, storage);
});

/// Marks a successful account login and clears any saved guest session.
Future<void> markLoggedIn(WidgetRef ref) async {
  await ref.read(preferencesStoreProvider).setBool(guestSessionKey, false);
  ref.read(guestModeProvider.notifier).state = false;
  ref.read(sessionProvider.notifier).set(SessionStatus.authenticated);
}

/// Restores the session on app start (shows the splash for a minimum time).
final sessionBootstrapProvider = FutureProvider<void>((ref) async {
  final delay = ref.read(splashDelayProvider);
  final prefs = ref.read(preferencesStoreProvider);

  if (prefs.getBool(guestSessionKey) ?? false) {
    await Future<void>.delayed(delay);
    ref.read(guestModeProvider.notifier).state = true;
    ref.read(sessionProvider.notifier).set(SessionStatus.guest);
    return;
  }

  var has = false;
  try {
    has = await ref.read(authRepositoryProvider).hasSession();
  } catch (_) {
    has = false;
  }
  await Future<void>.delayed(delay);
  ref
      .read(sessionProvider.notifier)
      .set(has ? SessionStatus.authenticated : SessionStatus.unauthenticated);
});
