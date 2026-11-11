import '../../../core/errors/app_exception.dart';
import '../../catalog/domain/catalog_repository.dart';
import '../domain/order.dart';
import '../domain/order_repository.dart';
import '../domain/order_store.dart';

/// In-memory implementation used when the orders API is not integrated.
///
/// It behaves like a server: it re-reads prices and stock from the catalog and
/// recomputes totals instead of trusting the client. Demo mode supplies a
/// seeded [OrderStore]; Firebase mode supplies an empty one.
class LocalOrderRepository implements OrderRepository {
  LocalOrderRepository(this._store, this._catalog,
      {this.latency = const Duration(milliseconds: 500)});
  final OrderStore _store;
  final CatalogRepository _catalog;
  final Duration latency;

  Future<void> _wait() => latency == Duration.zero
      ? Future<void>.value()
      : Future<void>.delayed(latency);

  @override
  Future<List<Order>> getOrders() async {
    await _wait();
    return List<Order>.of(_store.orders);
  }

  @override
  Future<Order> getOrder(String id) async {
    await _wait();
    final order = _store.find(id);
    if (order == null) {
      throw AppException(ErrorKind.notFound, 'Order not found.');
    }
    return order;
  }

  @override
  Future<Order> placeOrder(PlaceOrderRequest request) async {
    await _wait();
    if (request.lines.isEmpty) {
      throw AppException(ErrorKind.validation, 'Your cart is empty.');
    }
    final store = await _catalog.getStore(request.storeId);
    if (!store.isOpen) {
      throw AppException(
          ErrorKind.validation, '${store.name} is currently closed.');
    }

    final items = <OrderItem>[];
    for (final line in request.lines) {
      final product = await _catalog.getProduct(line.productId);
      if (product.storeId != store.id) {
        throw AppException(ErrorKind.validation,
            '${product.name} does not belong to ${store.name}.');
      }
      if (line.quantity <= 0) {
        throw AppException(
            ErrorKind.validation, 'Invalid quantity for ${product.name}.');
      }
      if (!product.inStock) {
        throw AppException(
            ErrorKind.conflict, '${product.name} is out of stock.');
      }
      if (line.quantity > product.stock) {
        throw AppException(ErrorKind.conflict,
            'Only ${product.stock} of ${product.name} available.');
      }
      items.add(OrderItem(
        productId: product.id,
        name: product.name,
        emoji: product.emoji,
        unitPrice: product.price,
        quantity: line.quantity,
      ));
    }

    final subtotal = items.fold<double>(0, (sum, item) => sum + item.lineTotal);
    if (subtotal < store.minOrder) {
      throw AppException(
        ErrorKind.validation,
        'Minimum order for ${store.name} is EGP ${store.minOrder.toStringAsFixed(2)}.',
      );
    }

    final now = DateTime.now();
    final order = Order(
      id: _store.nextOrderId(),
      storeId: store.id,
      storeName: store.name,
      items: items,
      subtotal: subtotal,
      deliveryFee: store.deliveryFee,
      total: subtotal + store.deliveryFee,
      status: OrderStatus.placed,
      paymentMethod: request.paymentMethod,
      address: request.address,
      createdAt: now,
      statusTimes: {OrderStatus.placed: now},
    );
    _store.add(order);
    return order;
  }

  @override
  Future<Order> cancelOrder(String id) async {
    await _wait();
    final order = _store.find(id);
    if (order == null) {
      throw AppException(ErrorKind.notFound, 'Order not found.');
    }
    if (!order.canCancel) {
      throw AppException(
          ErrorKind.conflict, 'This order can no longer be cancelled.');
    }
    return _store.setStatus(id, OrderStatus.cancelled);
  }
}
