import 'dart:math' as math;

import '../../../core/mock/demo_data.dart';
import '../../orders/domain/order.dart';
import '../../orders/domain/order_repository.dart';
import '../../orders/domain/order_store.dart';
import '../domain/tracking.dart';

/// Simulated live tracking shared by demo mode and local checkout. It advances
/// the stored order through its statuses so order history stays consistent.
class SimulatedTrackingRepository implements TrackingRepository {
  SimulatedTrackingRepository(
    this._store,
    this._orders, {
    this.stepDelay = const Duration(seconds: 3),
    this.tick = const Duration(seconds: 1),
    this.ticks = 10,
  });
  final OrderStore _store;
  final OrderRepository _orders;
  final Duration stepDelay;
  final Duration tick;
  final int ticks;
  final Map<String, double> _courierProgress = {};

  @override
  Stream<TrackingUpdate> watch(String orderId) async* {
    var order = await _orders.getOrder(orderId);
    final route = GeoRoute(
        DemoData.storeLocation(order.storeId), DemoData.customerLocation);
    yield _update(order, route);

    while (order.status.isActive) {
      if (order.status == OrderStatus.onTheWay) {
        final done = _courierProgress[orderId] ?? 0.0;
        for (var i = (done * ticks).round() + 1; i <= ticks; i++) {
          await Future<void>.delayed(tick);
          _courierProgress[orderId] = i / ticks;
          yield _update(order, route);
        }
        order = _store.setStatus(orderId, OrderStatus.delivered);
        yield _update(order, route);
      } else {
        await Future<void>.delayed(stepDelay);
        final fresh = _store.find(orderId);
        if (fresh == null || !fresh.status.isActive) {
          if (fresh != null) yield _update(fresh, route);
          return;
        }
        order = _store.setStatus(orderId, order.status.next!);
        yield _update(order, route);
      }
    }
  }

  TrackingUpdate _update(Order order, GeoRoute route) {
    final progress = switch (order.status) {
      OrderStatus.onTheWay => _courierProgress[order.id] ?? 0.0,
      OrderStatus.delivered => 1.0,
      _ => 0.0,
    };
    final eta = switch (order.status) {
      OrderStatus.placed => 30,
      OrderStatus.confirmed => 25,
      OrderStatus.preparing => 18,
      OrderStatus.onTheWay => math.max(1, ((1 - progress) * 8).ceil()),
      _ => null,
    };
    return TrackingUpdate(
      orderId: order.id,
      status: order.status,
      storeLocation: route.start,
      destination: route.end,
      courier: order.courier,
      courierLocation:
          order.courier == null || order.status == OrderStatus.cancelled
              ? null
              : route.at(progress),
      etaMinutes: eta,
      updatedAt: DateTime.now(),
    );
  }
}
