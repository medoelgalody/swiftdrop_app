import '../domain/order.dart';
import '../domain/order_store.dart';

/// Courier shown while an order is being delivered locally. This is
/// presentation-only data for the simulated tracking screen.
const _localCourier = Courier(
  name: 'Omar Hassan',
  vehicle: 'Motorbike',
  rating: 4.9,
  plate: 'SD 4821',
);

/// In-memory order store for Firebase mode, where the orders/payment API is
/// intentionally not called. Orders survive while the app process is alive and
/// are cleared on restart.
class LocalOrderStore implements OrderStore {
  final List<Order> _orders = [];
  int _nextOrder = 1001;

  @override
  List<Order> get orders => List<Order>.unmodifiable(_orders);

  @override
  String nextOrderId() => 'SD-${_nextOrder++}';

  @override
  Order? find(String id) {
    for (final order in _orders) {
      if (order.id == id) return order;
    }
    return null;
  }

  @override
  void add(Order order) => _orders.insert(0, order);

  @override
  Order setStatus(String id, OrderStatus status) {
    final index = _orders.indexWhere((order) => order.id == id);
    if (index < 0) {
      throw StateError('Order $id not found.');
    }
    final order = _orders[index];
    final times = Map<OrderStatus, DateTime>.from(order.statusTimes)
      ..[status] = DateTime.now();
    final updated = order.copyWith(
      status: status,
      statusTimes: times,
      courier: status == OrderStatus.confirmed ? _localCourier : order.courier,
    );
    _orders[index] = updated;
    return updated;
  }
}
