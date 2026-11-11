import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../core/errors/app_exception.dart';
import '../domain/catalog_models.dart';
import '../domain/catalog_repository.dart';

/// Firestore-backed catalog: categories, stores and products are read from
/// `categories`, `stores` and `products` collections in the Firebase project.
///
/// The collections are public-read/deny-write (see `firestore.rules`); catalog
/// editing is done from the Firebase console or an admin backend.
class FirestoreCatalogRepository implements CatalogRepository {
  FirestoreCatalogRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static const _categoryIcons = <String, IconData>{
    'grocery': Icons.local_grocery_store_rounded,
    'restaurant': Icons.restaurant_rounded,
    'pharmacy': Icons.local_pharmacy_rounded,
    'bakery': Icons.bakery_dining_rounded,
    'cafe': Icons.local_cafe_rounded,
  };

  static const _storeIcons = <String, IconData>{
    'basket': Icons.shopping_basket_rounded,
    'lunch': Icons.lunch_dining_rounded,
    'pharmacy': Icons.local_pharmacy_rounded,
    'bakery': Icons.bakery_dining_rounded,
    'cafe': Icons.local_cafe_rounded,
    'eco': Icons.eco_rounded,
    'storefront': Icons.storefront_rounded,
  };

  @override
  Future<List<StoreCategory>> getCategories() => _guard(() async {
        final snap = await _db.collection('categories').get();
        final list = snap.docs.map(_categoryFromDoc).toList()
          ..sort((a, b) => a.name.compareTo(b.name));
        return list;
      });

  @override
  Future<List<Store>> getStores({String? categoryId, String? query}) =>
      _guard(() async {
        Query<Map<String, dynamic>> ref = _db.collection('stores');
        if (categoryId != null && categoryId.isNotEmpty) {
          ref = ref.where('categoryId', isEqualTo: categoryId);
        }
        final snap = await ref.get();
        var stores = snap.docs.map(_storeFromDoc).toList();

        final q = (query ?? '').trim().toLowerCase();
        if (q.isNotEmpty) {
          final productSnapshot = await _db.collection('products').get();
          final matchingStoreIds = productSnapshot.docs
              .where((doc) {
                final data = doc.data();
                final name = (data['name'] as String? ?? '').toLowerCase();
                final description =
                    (data['description'] as String? ?? '').toLowerCase();
                return name.contains(q) || description.contains(q);
              })
              .map((doc) => doc.data()['storeId'] as String? ?? '')
              .where((id) => id.isNotEmpty)
              .toSet();
          stores = stores
              .where((s) =>
                  s.name.toLowerCase().contains(q) ||
                  s.tagline.toLowerCase().contains(q) ||
                  matchingStoreIds.contains(s.id))
              .toList();
        }

        stores.sort((a, b) {
          final byOrder = _sortOrder(a.id).compareTo(_sortOrder(b.id));
          return byOrder != 0 ? byOrder : a.name.compareTo(b.name);
        });
        return stores;
      });

  @override
  Future<Store> getStore(String id) => _guard(() async {
        final doc = await _db.collection('stores').doc(id).get();
        if (!doc.exists) {
          throw AppException(ErrorKind.notFound, 'Store not found.');
        }
        return _storeFromDoc(doc);
      });

  @override
  Future<List<Product>> getProducts({
    required String storeId,
    String? query,
  }) =>
      _guard(() async {
        final snap = await _db
            .collection('products')
            .where('storeId', isEqualTo: storeId)
            .get();
        final q = (query ?? '').trim().toLowerCase();
        final products = snap.docs
            .map(_productFromDoc)
            .where((p) =>
                q.isEmpty ||
                p.name.toLowerCase().contains(q) ||
                p.description.toLowerCase().contains(q))
            .toList()
          ..sort((a, b) {
            final byOrder = _sortOrder(a.id).compareTo(_sortOrder(b.id));
            return byOrder != 0 ? byOrder : a.name.compareTo(b.name);
          });
        return products;
      });

  @override
  Future<Product> getProduct(String id) => _guard(() async {
        final doc = await _db.collection('products').doc(id).get();
        if (!doc.exists) {
          throw AppException(ErrorKind.notFound, 'Product not found.');
        }
        return _productFromDoc(doc);
      });

  StoreCategory _categoryFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return StoreCategory(
      id: doc.id,
      name: data['name'] as String? ?? doc.id,
      icon: _categoryIcons[data['icon']] ?? Icons.storefront_rounded,
    );
  }

  Store _storeFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Store(
      id: doc.id,
      name: data['name'] as String? ?? doc.id,
      categoryId: data['categoryId'] as String? ?? '',
      tagline: data['tagline'] as String? ?? '',
      rating: _double(data['rating']),
      reviewCount: _int(data['reviewCount']),
      etaMinMinutes: _int(data['etaMinMinutes']),
      etaMaxMinutes: _int(data['etaMaxMinutes']),
      deliveryFee: _double(data['deliveryFee']),
      minOrder: _double(data['minOrder']),
      distanceKm: _double(data['distanceKm']),
      isOpen: data['isOpen'] as bool? ?? true,
      color: Color(_int(data['colorValue'], fallback: 0xFFC8450F)),
      icon: _storeIcons[data['icon']] ?? Icons.storefront_rounded,
      imageAsset: data['imageAsset'] as String?,
      featured: data['featured'] as bool? ?? false,
    );
  }

  Product _productFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Product(
      id: doc.id,
      storeId: data['storeId'] as String? ?? '',
      section: data['section'] as String? ?? '',
      name: data['name'] as String? ?? doc.id,
      description: data['description'] as String? ?? '',
      price: _double(data['price']),
      emoji: data['emoji'] as String? ?? '🛍️',
      stock: _int(data['stock']),
    );
  }

  static int _sortOrder(String id) {
    // Seed data uses ids like s1, s2, ... / s1-p1, s1-p2, ...
    final match = RegExp(r'(\d+)').firstMatch(id);
    return match == null ? 0 : int.tryParse(match.group(1)!) ?? 0;
  }

  static double _double(Object? value) =>
      value is num ? value.toDouble() : double.tryParse('$value') ?? 0;

  static int _int(Object? value, {int fallback = 0}) =>
      value is num ? value.toInt() : int.tryParse('$value') ?? fallback;

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw _mapError(e);
    } catch (e) {
      throw AppException(
          ErrorKind.unknown, 'Could not load the store catalog.');
    }
  }

  static AppException _mapError(FirebaseException e) {
    return switch (e.code) {
      'unavailable' => AppException(ErrorKind.network,
          'Cannot reach the store catalog. Check your connection.'),
      'deadline-exceeded' => AppException(ErrorKind.network,
          'The store catalog took too long to load. Try again.'),
      'permission-denied' => AppException(ErrorKind.forbidden,
          'The store catalog is not readable. Check the Firestore rules.'),
      'not-found' => AppException(ErrorKind.notFound, 'Store not found.'),
      _ => AppException(ErrorKind.unknown, 'Could not load the store catalog.'),
    };
  }
}
