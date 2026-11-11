import '../../../core/errors/app_exception.dart';
import '../../../core/mock/demo_data.dart';
import '../domain/catalog_models.dart';
import '../domain/catalog_repository.dart';

/// DEMO MODE ONLY. Serves local sample data with a short fake latency so
/// loading states are visible.
class MockCatalogRepository implements CatalogRepository {
  MockCatalogRepository({this.latency = const Duration(milliseconds: 350)});
  final Duration latency;

  Future<void> _wait() => latency == Duration.zero
      ? Future<void>.value()
      : Future<void>.delayed(latency);

  @override
  Future<List<StoreCategory>> getCategories() async {
    await _wait();
    return DemoData.categories;
  }

  @override
  Future<List<Store>> getStores({String? categoryId, String? query}) async {
    await _wait();
    var list = DemoData.stores.toList();
    if (categoryId != null)
      list = list.where((s) => s.categoryId == categoryId).toList();
    final q = (query ?? '').trim().toLowerCase();
    if (q.isNotEmpty) {
      final idsWithProduct = DemoData.products
          .where((p) => p.name.toLowerCase().contains(q))
          .map((p) => p.storeId)
          .toSet();
      list = list
          .where((s) =>
              s.name.toLowerCase().contains(q) ||
              s.tagline.toLowerCase().contains(q) ||
              idsWithProduct.contains(s.id))
          .toList();
    }
    return list;
  }

  @override
  Future<Store> getStore(String id) async {
    await _wait();
    for (final s in DemoData.stores) {
      if (s.id == id) return s;
    }
    throw AppException(ErrorKind.notFound, 'Store not found.');
  }

  @override
  Future<List<Product>> getProducts(
      {required String storeId, String? query}) async {
    await _wait();
    final q = (query ?? '').trim().toLowerCase();
    return DemoData.products
        .where((p) => p.storeId == storeId)
        .where((p) =>
            q.isEmpty ||
            p.name.toLowerCase().contains(q) ||
            p.description.toLowerCase().contains(q))
        .toList();
  }

  @override
  Future<Product> getProduct(String id) async {
    await _wait();
    for (final p in DemoData.products) {
      if (p.id == id) return p;
    }
    throw AppException(ErrorKind.notFound, 'Product not found.');
  }
}
