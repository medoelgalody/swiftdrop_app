import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:swiftdrop_app/app/providers.dart';
import 'package:swiftdrop_app/core/auth/token_storage.dart';
import 'package:swiftdrop_app/core/mock/mock_backend.dart';
import 'package:swiftdrop_app/features/auth/data/mock_auth_repository.dart';
import 'package:swiftdrop_app/features/auth/presentation/auth_state.dart';
import 'package:swiftdrop_app/features/catalog/data/mock_catalog_repository.dart';
import 'package:swiftdrop_app/features/orders/data/local_order_repository.dart';
import 'package:swiftdrop_app/features/profile/data/mock_profile_repository.dart';
import 'package:swiftdrop_app/features/tracking/data/simulated_tracking_repository.dart';

/// Wires every repository to its mock implementation with (almost) no latency.
/// Tests use this instead of --dart-define because AppConfig is compile-time.
List<Override> demoOverrides({MockBackend? backend}) {
  final b = backend ?? MockBackend();
  final storage = InMemoryTokenStorage();
  final catalog = MockCatalogRepository(latency: Duration.zero);
  final orders = LocalOrderRepository(b, catalog, latency: Duration.zero);
  return [
    mockBackendProvider.overrideWithValue(b),
    tokenStorageProvider.overrideWithValue(storage),
    authRepositoryProvider.overrideWithValue(
        MockAuthRepository(b, storage, latency: Duration.zero)),
    catalogRepositoryProvider.overrideWithValue(catalog),
    localCheckoutProvider.overrideWithValue(false),
    orderRepositoryProvider.overrideWithValue(orders),
    trackingRepositoryProvider.overrideWithValue(SimulatedTrackingRepository(
      b,
      orders,
      stepDelay: const Duration(milliseconds: 20),
      tick: const Duration(milliseconds: 5),
      ticks: 2,
    )),
    profileRepositoryProvider
        .overrideWithValue(MockProfileRepository(b, latency: Duration.zero)),
    splashDelayProvider.overrideWithValue(Duration.zero),
  ];
}
