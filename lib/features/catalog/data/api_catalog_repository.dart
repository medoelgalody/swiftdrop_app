import '../../../core/errors/app_exception.dart';
import '../domain/catalog_models.dart';
import '../domain/catalog_repository.dart';

/// Real API implementation: NOT integrated yet (backend contract unknown).
/// Fails loudly instead of showing fake data. Implement with Dio + DTO mapping
/// once the store/product endpoints are confirmed (see docs/API_INTEGRATION.md).
class ApiCatalogRepository implements CatalogRepository {
  static final _err =
      AppException(ErrorKind.unknown, 'The stores API is not integrated yet.');

  @override
  Future<List<StoreCategory>> getCategories() => Future.error(_err);
  @override
  Future<List<Store>> getStores({String? categoryId, String? query}) =>
      Future.error(_err);
  @override
  Future<Store> getStore(String id) => Future.error(_err);
  @override
  Future<List<Product>> getProducts({required String storeId, String? query}) =>
      Future.error(_err);
  @override
  Future<Product> getProduct(String id) => Future.error(_err);
}
