import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../catalog/domain/catalog_models.dart';
import '../domain/cart_state.dart';

/// Local cart. In the real app a server-side (Redis) cart would replace this
/// behind the same provider; totals shown here are never authoritative.
class CartNotifier extends StateNotifier<CartState> {
  CartNotifier() : super(const CartState());

  AddResult add(Store store, Product product) {
    if (!store.isOpen) return AddResult.storeClosed;
    if (!product.inStock) return AddResult.outOfStock;
    if (!state.isEmpty && state.store?.id != store.id)
      return AddResult.differentStore;
    final qty = state.quantityOf(product.id);
    if (qty >= product.stock) return AddResult.stockLimit;
    final items = [...state.items];
    final i = items.indexWhere((e) => e.product.id == product.id);
    if (i >= 0) {
      items[i] = CartItem(product, qty + 1);
    } else {
      items.add(CartItem(product, 1));
    }
    state = CartState(store: store, items: items);
    return AddResult.added;
  }

  void replaceWith(Store store, Product product) {
    state = const CartState();
    add(store, product);
  }

  /// Returns false when the stock limit is reached.
  bool increment(String productId) {
    final i = state.items.indexWhere((e) => e.product.id == productId);
    if (i < 0) return false;
    final item = state.items[i];
    if (item.quantity >= item.product.stock) return false;
    final items = [...state.items];
    items[i] = CartItem(item.product, item.quantity + 1);
    state = CartState(store: state.store, items: items);
    return true;
  }

  void decrement(String productId) {
    final i = state.items.indexWhere((e) => e.product.id == productId);
    if (i < 0) return;
    final item = state.items[i];
    if (item.quantity <= 1) {
      remove(productId);
      return;
    }
    final items = [...state.items];
    items[i] = CartItem(item.product, item.quantity - 1);
    state = CartState(store: state.store, items: items);
  }

  void remove(String productId) {
    final items = state.items.where((e) => e.product.id != productId).toList();
    state = items.isEmpty
        ? const CartState()
        : CartState(store: state.store, items: items);
  }

  void clear() => state = const CartState();
}

final cartProvider =
    StateNotifierProvider<CartNotifier, CartState>((_) => CartNotifier());

/// Shared "add to cart" behaviour for every screen (handles stock, closed
/// stores and the one-store-per-cart rule).
Future<void> addToCart(
    BuildContext context, WidgetRef ref, Store store, Product product) async {
  final cart = ref.read(cartProvider.notifier);
  final result = cart.add(store, product);
  switch (result) {
    case AddResult.added:
      HapticFeedback.lightImpact();
      break;
    case AddResult.outOfStock:
      showSnack(context, '${product.name} is out of stock.');
    case AddResult.stockLimit:
      showSnack(context, 'Only ${product.stock} of ${product.name} available.');
    case AddResult.storeClosed:
      showSnack(context, '${store.name} is closed right now.');
    case AddResult.differentStore:
      final current = ref.read(cartProvider).store?.name ?? 'another store';
      final ok = await confirmDialog(
        context,
        title: 'Start a new cart?',
        message:
            'Your cart has items from $current. Adding from ${store.name} will clear it.',
        confirmLabel: 'Start new cart',
      );
      if (ok) {
        cart.replaceWith(store, product);
        HapticFeedback.lightImpact();
      }
  }
}

/// Increment with a user-visible message when the stock limit is reached.
void incrementItem(BuildContext context, WidgetRef ref, Product product) {
  if (!ref.read(cartProvider.notifier).increment(product.id)) {
    showSnack(context, 'Only ${product.stock} of ${product.name} available.');
  }
}
