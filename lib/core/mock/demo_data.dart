import 'package:flutter/material.dart';
import '../../features/catalog/domain/catalog_models.dart';
import '../../features/orders/domain/order.dart';
import '../../features/profile/domain/profile.dart';
import '../../features/tracking/domain/tracking.dart';

/// Local sample data for DEMO MODE only. All names, prices and people are
/// fictional. Never used when AppConfig.useMock is false.
class DemoData {
  static const demoEmail = 'demo@swiftdrop.app';
  static const demoPassword = 'Demo@1234';
  static const demoOtp = '123456';

  static const customerLocation = GeoPoint(31.1990, 29.9260);
  static const _storeLocations = <String, GeoPoint>{
    's1': GeoPoint(31.2050, 29.9150),
    's2': GeoPoint(31.2042, 29.9175),
    's3': GeoPoint(31.2035, 29.9140),
    's4': GeoPoint(31.2055, 29.9165),
    's5': GeoPoint(31.2030, 29.9190),
    's6': GeoPoint(31.2060, 29.9130),
  };
  static GeoPoint storeLocation(String storeId) =>
      _storeLocations[storeId] ?? _storeLocations['s1']!;

  static const courier = Courier(
      name: 'Omar Hassan',
      vehicle: 'Motorbike',
      rating: 4.9,
      plate: 'DEMO 123');

  static const profile = UserProfile(
    fullName: 'Demo Customer',
    email: demoEmail,
    phone: '01000000000',
    street: '25 Corniche Road',
    building: 'Apt 4B',
    city: 'Alexandria',
  );

  static const categories = <StoreCategory>[
    StoreCategory(
        id: 'groceries',
        name: 'Groceries',
        icon: Icons.local_grocery_store_rounded),
    StoreCategory(
        id: 'restaurants', name: 'Restaurants', icon: Icons.restaurant_rounded),
    StoreCategory(
        id: 'pharmacy', name: 'Pharmacy', icon: Icons.local_pharmacy_rounded),
    StoreCategory(
        id: 'bakery', name: 'Bakery', icon: Icons.bakery_dining_rounded),
    StoreCategory(id: 'coffee', name: 'Coffee', icon: Icons.local_cafe_rounded),
  ];

  static const stores = <Store>[
    Store(
      id: 's1',
      name: 'Fresh Basket Market',
      categoryId: 'groceries',
      tagline: 'Everyday groceries and fresh produce',
      rating: 4.7,
      reviewCount: 312,
      etaMinMinutes: 20,
      etaMaxMinutes: 30,
      deliveryFee: 15,
      minOrder: 50,
      distanceKm: 1.2,
      isOpen: true,
      color: Color(0xFF2E8B57),
      icon: Icons.shopping_basket_rounded,
      imageAsset: 'assets/stores/groceries.jpg',
      featured: true,
    ),
    Store(
      id: 's2',
      name: 'Burger Lab',
      categoryId: 'restaurants',
      tagline: 'Smash burgers and loaded fries',
      rating: 4.6,
      reviewCount: 540,
      etaMinMinutes: 25,
      etaMaxMinutes: 35,
      deliveryFee: 20,
      minOrder: 80,
      distanceKm: 2.1,
      isOpen: true,
      color: Color(0xFFC8450F),
      icon: Icons.lunch_dining_rounded,
      imageAsset: 'assets/stores/restaurant.jpg',
      featured: true,
    ),
    Store(
      id: 's3',
      name: 'CityCare Pharmacy',
      categoryId: 'pharmacy',
      tagline: 'Health essentials and personal care',
      rating: 4.8,
      reviewCount: 198,
      etaMinMinutes: 15,
      etaMaxMinutes: 25,
      deliveryFee: 10,
      minOrder: 0,
      distanceKm: 0.8,
      isOpen: true,
      color: Color(0xFF2A6FD0),
      icon: Icons.local_pharmacy_rounded,
      imageAsset: 'assets/stores/pharmacy.jpg',
    ),
    Store(
      id: 's4',
      name: 'Golden Crust Bakery',
      categoryId: 'bakery',
      tagline: 'Fresh bread and pastries every morning',
      rating: 4.9,
      reviewCount: 421,
      etaMinMinutes: 20,
      etaMaxMinutes: 30,
      deliveryFee: 15,
      minOrder: 40,
      distanceKm: 1.6,
      isOpen: true,
      color: Color(0xFFB8860B),
      icon: Icons.bakery_dining_rounded,
      imageAsset: 'assets/stores/bakery.jpg',
      featured: true,
    ),
    Store(
      id: 's5',
      name: 'Bean & Brew',
      categoryId: 'coffee',
      tagline: 'Specialty coffee and cold brew',
      rating: 4.5,
      reviewCount: 275,
      etaMinMinutes: 10,
      etaMaxMinutes: 20,
      deliveryFee: 12,
      minOrder: 0,
      distanceKm: 0.5,
      isOpen: true,
      color: Color(0xFF6F4E37),
      icon: Icons.local_cafe_rounded,
      imageAsset: 'assets/stores/cafe.jpg',
      featured: true,
    ),
    Store(
      id: 's6',
      name: 'Green Corner Grocer',
      categoryId: 'groceries',
      tagline: 'Organic fruit, veg and pantry staples',
      rating: 4.4,
      reviewCount: 143,
      etaMinMinutes: 30,
      etaMaxMinutes: 40,
      deliveryFee: 18,
      minOrder: 60,
      distanceKm: 3.4,
      isOpen: false,
      color: Color(0xFF4C9A2A),
      icon: Icons.eco_rounded,
      imageAsset: 'assets/stores/organic.jpg',
    ),
  ];

  static Product _p(String id, String storeId, String section, String name,
          String desc, double price, String emoji, int stock) =>
      Product(
          id: id,
          storeId: storeId,
          section: section,
          name: name,
          description: desc,
          price: price,
          emoji: emoji,
          stock: stock);

  static final List<Product> products = [
    // Fresh Basket Market
    _p('s1-p1', 's1', 'Produce', 'Bananas (1 kg)', 'Sweet, ripe bananas.', 32,
        '🍌', 40),
    _p('s1-p2', 's1', 'Produce', 'Red Tomatoes (1 kg)', 'Juicy salad tomatoes.',
        28, '🍅', 35),
    _p('s1-p3', 's1', 'Produce', 'Strawberries (500 g)',
        'Fresh seasonal strawberries.', 65, '🍓', 12),
    _p('s1-p4', 's1', 'Dairy', 'Fresh Milk (1 L)', 'Full-fat pasteurised milk.',
        38.5, '🥛', 50),
    _p('s1-p5', 's1', 'Dairy', 'Free-Range Eggs (12)', 'Large free-range eggs.',
        72, '🥚', 30),
    _p('s1-p6', 's1', 'Pantry', 'Basmati Rice (1 kg)',
        'Long-grain aromatic rice.', 55, '🍚', 25),
    _p('s1-p7', 's1', 'Pantry', 'Olive Oil (500 ml)', 'Extra virgin olive oil.',
        189, '🫒', 0),
    // Burger Lab
    _p('s2-p1', 's2', 'Burgers', 'Classic Smash',
        'Beef patty, cheese, pickles, house sauce.', 120, '🍔', 40),
    _p('s2-p2', 's2', 'Burgers', 'Double Cheese Smash',
        'Two patties, double cheese.', 165, '🍔', 40),
    _p('s2-p3', 's2', 'Burgers', 'Crispy Chicken Burger',
        'Crunchy chicken, slaw, mayo.', 135, '🍗', 30),
    _p('s2-p4', 's2', 'Sides', 'Loaded Fries',
        'Fries with cheese sauce and jalapeños.', 70, '🍟', 45),
    _p('s2-p5', 's2', 'Sides', 'Onion Rings', 'Golden beer-battered rings.', 55,
        '🧅', 40),
    _p('s2-p6', 's2', 'Drinks', 'Fresh Lemonade', 'Squeezed to order.', 40,
        '🍋', 60),
    _p('s2-p7', 's2', 'Drinks', 'Chocolate Shake', 'Thick chocolate milkshake.',
        65, '🥤', 40),
    // CityCare Pharmacy (over-the-counter items only)
    _p('s3-p1', 's3', 'Wellness', 'Vitamin C 1000 mg (30)',
        'Daily vitamin C tablets.', 95, '💊', 40),
    _p('s3-p2', 's3', 'Wellness', 'Sunscreen SPF 50',
        'Water-resistant, 100 ml.', 210, '☀️', 20),
    _p('s3-p3', 's3', 'Personal care', 'Hand Sanitizer (250 ml)',
        'Alcohol-based gel.', 45, '🧴', 60),
    _p('s3-p4', 's3', 'Personal care', 'Face Masks (50)',
        'Disposable 3-layer masks.', 60, '😷', 50),
    _p('s3-p5', 's3', 'First aid', 'Adhesive Bandages (40)', 'Assorted sizes.',
        25, '🩹', 80),
    _p('s3-p6', 's3', 'First aid', 'Digital Thermometer',
        'Fast-read, with case.', 150, '🌡️', 15),
    // Golden Crust Bakery
    _p('s4-p1', 's4', 'Pastries', 'Butter Croissant',
        'Flaky all-butter croissant.', 35, '🥐', 40),
    _p('s4-p2', 's4', 'Bread', 'Sourdough Loaf', 'Slow-fermented, crusty loaf.',
        60, '🍞', 20),
    _p('s4-p3', 's4', 'Bread', 'Baguette', 'Classic French baguette.', 25, '🥖',
        30),
    _p('s4-p4', 's4', 'Pastries', 'Chocolate Muffin', 'Double chocolate chunk.',
        38, '🧁', 25),
    _p('s4-p5', 's4', 'Pastries', 'Soft Pretzel', 'Warm, salted pretzel.', 30,
        '🥨', 25),
    _p('s4-p6', 's4', 'Sweet', 'Strawberry Tart',
        'Limited batch: only 2 today.', 55, '🍰', 2),
    // Bean & Brew
    _p('s5-p1', 's5', 'Hot', 'Espresso', 'Double shot.', 45, '☕', 100),
    _p('s5-p2', 's5', 'Hot', 'Cappuccino', 'Espresso with steamed milk foam.',
        62, '☕', 100),
    _p('s5-p3', 's5', 'Hot', 'Matcha Latte',
        'Ceremonial matcha, oat or whole milk.', 75, '🍵', 60),
    _p('s5-p4', 's5', 'Cold', 'Iced Latte', 'Espresso over ice and milk.', 68,
        '🧋', 80),
    _p('s5-p5', 's5', 'Cold', 'Cold Brew', 'Steeped 18 hours.', 72, '🥤', 60),
    _p('s5-p6', 's5', 'Snacks', 'Chocolate Cookie', 'Baked in-store.', 30, '🍪',
        40),
    // Green Corner Grocer (closed in the demo)
    _p('s6-p1', 's6', 'Produce', 'Organic Avocados (3)', 'Ready to eat.', 48,
        '🥑', 20),
    _p('s6-p2', 's6', 'Produce', 'Baby Spinach (200 g)', 'Washed and ready.',
        30, '🥬', 20),
    _p('s6-p3', 's6', 'Pantry', 'Whole Wheat Pasta', '500 g pack.', 42, '🍝',
        30),
    _p('s6-p4', 's6', 'Pantry', 'Almond Milk (1 L)', 'Unsweetened.', 70, '🥛',
        20),
    _p('s6-p5', 's6', 'Pantry', 'Wild Honey (350 g)', 'Raw local honey.', 110,
        '🍯', 15),
    _p('s6-p6', 's6', 'Pantry', 'Mixed Nuts (250 g)', 'Roasted, unsalted.', 95,
        '🥜', 25),
  ];

  /// Order history that exists on a clean demo start (one delivered order).
  static List<Order> seedOrders() {
    final created = DateTime.now().subtract(const Duration(days: 1, hours: 2));
    DateTime t(int minutes) => created.add(Duration(minutes: minutes));
    return [
      Order(
        id: 'SD-1000',
        storeId: 's4',
        storeName: 'Golden Crust Bakery',
        items: const [
          OrderItem(
              productId: 's4-p1',
              name: 'Butter Croissant',
              emoji: '🥐',
              unitPrice: 35,
              quantity: 2),
          OrderItem(
              productId: 's4-p2',
              name: 'Sourdough Loaf',
              emoji: '🍞',
              unitPrice: 60,
              quantity: 1),
        ],
        subtotal: 130,
        deliveryFee: 15,
        total: 145,
        status: OrderStatus.delivered,
        paymentMethod: PaymentMethod.cashOnDelivery,
        address: const DeliveryAddress(
          fullName: 'Demo Customer',
          phone: '01000000000',
          street: '25 Corniche Road',
          building: 'Apt 4B',
          city: 'Alexandria',
        ),
        createdAt: created,
        statusTimes: {
          OrderStatus.placed: t(0),
          OrderStatus.confirmed: t(2),
          OrderStatus.preparing: t(6),
          OrderStatus.onTheWay: t(14),
          OrderStatus.delivered: t(31),
        },
        courier: courier,
      ),
    ];
  }
}
