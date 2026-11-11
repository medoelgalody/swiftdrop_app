import '../errors/app_exception.dart';
import '../../features/orders/domain/order.dart';
import '../../features/orders/domain/order_store.dart';
import '../../features/profile/domain/profile.dart';
import 'demo_data.dart';

class MockUser {
  MockUser({required this.name, required this.password, this.confirmed = true});
  final String name;
  String password;
  bool confirmed;
}

/// In-memory state shared by the mock repositories so every screen sees
/// consistent data. Lives only for the app session; [reset] restores the
/// clean demo state for repeatable recordings. DEMO MODE ONLY.
class MockBackend implements OrderStore {
  MockBackend() {
    reset();
  }

  @override
  late List<Order> orders;
  late UserProfile profile;
  late Map<String, MockUser> users;
  int _nextOrder = 1001;

  void reset() {
    orders = DemoData.seedOrders();
    profile = DemoData.profile;
    users = {
      DemoData.demoEmail:
          MockUser(name: 'Demo Customer', password: DemoData.demoPassword)
    };
    _nextOrder = 1001;
  }

  @override
  String nextOrderId() => 'SD-${_nextOrder++}';

  @override
  Order? find(String id) {
    for (final o in orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  @override
  void add(Order order) => orders.insert(0, order);

  @override
  Order setStatus(String id, OrderStatus status) {
    final i = orders.indexWhere((o) => o.id == id);
    if (i < 0) throw AppException(ErrorKind.notFound, 'Order not found.');
    final o = orders[i];
    final times = Map<OrderStatus, DateTime>.from(o.statusTimes)
      ..[status] = DateTime.now();
    final updated = o.copyWith(
      status: status,
      statusTimes: times,
      courier: status == OrderStatus.confirmed ? DemoData.courier : o.courier,
    );
    orders[i] = updated;
    return updated;
  }
}
