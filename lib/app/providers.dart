import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/firebase/firebase_bootstrap.dart';
import '../core/mock/mock_backend.dart';
import '../core/storage/preferences.dart';
import '../features/catalog/data/api_catalog_repository.dart';
import '../features/catalog/data/firestore_catalog_repository.dart';
import '../features/catalog/data/mock_catalog_repository.dart';
import '../features/catalog/domain/catalog_repository.dart';
import '../features/orders/data/local_order_repository.dart';
import '../features/orders/data/local_order_store.dart';
import '../features/orders/domain/order_repository.dart';
import '../features/orders/domain/order_store.dart';
import '../features/profile/data/api_profile_repository.dart';
import '../features/profile/data/firebase_profile_repository.dart';
import '../features/profile/data/guest_profile_repository.dart';
import '../features/profile/data/mock_profile_repository.dart';
import '../features/profile/data/profile_store.dart';
import '../features/profile/domain/profile.dart';
import '../features/tracking/data/simulated_tracking_repository.dart';
import '../features/tracking/domain/tracking.dart';
import 'config/app_config.dart';

/// THE switch between demo and real API: every repository below picks its
/// implementation from AppConfig.useMock. UI code only sees the interfaces.
/// (Auth repository is wired the same way in auth_state.dart.)
final mockBackendProvider = Provider<MockBackend>((_) => MockBackend());

/// True while the app is being used without an account. The router treats a
/// guest session like a signed-in one; only account-backed features (orders)
/// would need a real login once those APIs are wired.
final guestModeProvider = StateProvider<bool>((_) => false);

/// Overridden in `main()` with the real `shared_preferences` store. The memory
/// fallback keeps tests and unsupported platforms working.
final preferencesStoreProvider =
    Provider<PreferencesStore>((_) => MemoryPreferencesStore());

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  if (AppConfig.useMock) return MockCatalogRepository();
  // Firebase is the default real backend (auth + catalog) for this project.
  if (AppConfig.useFirebaseAuth && FirebaseBootstrap.initialized) {
    return FirestoreCatalogRepository();
  }
  return ApiCatalogRepository();
});

/// Session-scoped orders used in Firebase mode. The orders/payment API is not
/// integrated yet, so checkout stores orders locally instead of calling it.
final localOrderStoreProvider =
    Provider<LocalOrderStore>((_) => LocalOrderStore());

final localOrderRepositoryProvider = Provider<LocalOrderRepository>(
  (ref) => LocalOrderRepository(
    ref.watch(localOrderStoreProvider),
    ref.watch(catalogRepositoryProvider),
    latency: Duration.zero,
  ),
);

/// True when checkout should create the order locally and go straight to
/// tracking, without calling an orders/payment API. Demo mode (and tests that
/// exercise the demo flow) overrides this to `false`.
final localCheckoutProvider = Provider<bool>((_) => !AppConfig.useMock);

/// The mutable order store shared by checkout, order history and tracking.
final orderStoreProvider = Provider<OrderStore>((ref) {
  if (AppConfig.useMock) return ref.watch(mockBackendProvider);
  return ref.watch(localOrderStoreProvider);
});

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  if (AppConfig.useMock) {
    return LocalOrderRepository(
      ref.watch(mockBackendProvider),
      ref.watch(catalogRepositoryProvider),
    );
  }
  return ref.watch(localOrderRepositoryProvider);
});

final trackingRepositoryProvider = Provider<TrackingRepository>(
  (ref) => SimulatedTrackingRepository(
    ref.watch(orderStoreProvider),
    ref.watch(orderRepositoryProvider),
  ),
);

/// Persists edited profile details (phone, street, building, city) on device.
final profileStoreProvider = Provider<ProfileStore>(
  (ref) => ProfileStore(ref.watch(preferencesStoreProvider)),
);

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  if (ref.watch(guestModeProvider)) {
    return GuestProfileRepository(ref.watch(profileStoreProvider));
  }
  if (AppConfig.useMock) {
    return MockProfileRepository(
      ref.watch(mockBackendProvider),
      store: ref.watch(profileStoreProvider),
    );
  }
  if (AppConfig.useFirebaseAuth && FirebaseBootstrap.initialized) {
    return FirebaseProfileRepository(ref.watch(profileStoreProvider));
  }
  return ApiProfileRepository();
});
