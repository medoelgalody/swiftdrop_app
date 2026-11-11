import 'order.dart';

/// Mutable order storage used by local checkout and simulated tracking.
///
/// Demo mode backs this with `MockBackend`'s seeded data; Firebase mode backs
/// it with an empty, session-scoped store. Treat [orders] as read-only.
abstract class OrderStore {
  List<Order> get orders;
  String nextOrderId();
  Order? find(String id);
  void add(Order order);
  Order setStatus(String id, OrderStatus status);
}
