import 'catalog_models.dart';

abstract class CatalogRepository {
  Future<List<StoreCategory>> getCategories();
  Future<List<Store>> getStores({String? categoryId, String? query});
  Future<Store> getStore(String id);
  Future<List<Product>> getProducts({required String storeId, String? query});
  Future<Product> getProduct(String id);
}
