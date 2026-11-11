import 'package:flutter/material.dart';

// NOTE: colour/icon are presentation hints. With the real API these would be
// mapped from category/store fields (or logo URLs) in the DTO -> model mapper.

class StoreCategory {
  const StoreCategory(
      {required this.id, required this.name, required this.icon});
  final String id;
  final String name;
  final IconData icon;
}

class Store {
  const Store({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.tagline,
    required this.rating,
    required this.reviewCount,
    required this.etaMinMinutes,
    required this.etaMaxMinutes,
    required this.deliveryFee,
    required this.minOrder,
    required this.distanceKm,
    required this.isOpen,
    required this.color,
    required this.icon,
    this.imageAsset,
    this.featured = false,
  });

  final String id;
  final String name;
  final String categoryId;
  final String tagline;
  final double rating;
  final int reviewCount;
  final int etaMinMinutes;
  final int etaMaxMinutes;
  final double deliveryFee;
  final double minOrder;
  final double distanceKm;
  final bool isOpen;
  final Color color;
  final IconData icon;

  /// Local banner photo for the storefront. Optional so API-backed stores can
  /// supply a remote/placeholder image later without breaking the model.
  final String? imageAsset;
  final bool featured;

  String get eta => '$etaMinMinutes-$etaMaxMinutes min';
}

class Product {
  const Product({
    required this.id,
    required this.storeId,
    required this.section,
    required this.name,
    required this.description,
    required this.price,
    required this.emoji,
    required this.stock,
  });

  final String id;
  final String storeId;
  final String section;
  final String name;
  final String description;
  final double price;
  final String emoji;
  final int stock;

  bool get inStock => stock > 0;
}
