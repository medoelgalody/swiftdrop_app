import '../../catalog/domain/catalog_models.dart';

class CartItem {
  const CartItem(this.product, this.quantity);
  final Product product;
  final int quantity;
  double get lineTotal => product.price * quantity;
}

enum AddResult { added, outOfStock, stockLimit, differentStore, storeClosed }

/// Client-side cart view. Totals here are DISPLAY ONLY: the backend (or mock
/// order repository) recomputes prices, stock and totals when the order is placed.
class CartState {
  const CartState({this.store, this.items = const []});
  final Store? store;
  final List<CartItem> items;

  bool get isEmpty => items.isEmpty;
  int get itemCount => items.fold(0, (s, i) => s + i.quantity);
  double get subtotal => items.fold(0.0, (s, i) => s + i.lineTotal);
  double get deliveryFee => isEmpty ? 0 : (store?.deliveryFee ?? 0);
  double get total => subtotal + deliveryFee;
  double get minOrder => store?.minOrder ?? 0;
  bool get meetsMinimum => subtotal >= minOrder;

  int quantityOf(String productId) {
    for (final i in items) {
      if (i.product.id == productId) return i.quantity;
    }
    return 0;
  }
}
