import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/providers.dart';
import '../domain/catalog_models.dart';

final categoriesProvider = FutureProvider.autoDispose<List<StoreCategory>>(
  (ref) => ref.watch(catalogRepositoryProvider).getCategories(),
);

/// Unfiltered list used by the home screen.
final allStoresProvider = FutureProvider.autoDispose<List<Store>>(
  (ref) => ref.watch(catalogRepositoryProvider).getStores(),
);

/// Search text and category chosen on the Stores tab (also set from Home).
final storeQueryProvider = StateProvider<String>((_) => '');
final storeCategoryProvider = StateProvider<String?>((_) => null);

final storesProvider = FutureProvider.autoDispose<List<Store>>((ref) {
  final q = ref.watch(storeQueryProvider);
  final c = ref.watch(storeCategoryProvider);
  return ref
      .watch(catalogRepositoryProvider)
      .getStores(categoryId: c, query: q);
});

final storeProvider = FutureProvider.autoDispose.family<Store, String>(
  (ref, id) => ref.watch(catalogRepositoryProvider).getStore(id),
);

final productProvider = FutureProvider.autoDispose.family<Product, String>(
  (ref, id) => ref.watch(catalogRepositoryProvider).getProduct(id),
);

/// Argument is a record: (storeId, searchQuery).
final storeProductsProvider =
    FutureProvider.autoDispose.family<List<Product>, (String, String)>(
  (ref, args) => ref
      .watch(catalogRepositoryProvider)
      .getProducts(storeId: args.$1, query: args.$2),
);
