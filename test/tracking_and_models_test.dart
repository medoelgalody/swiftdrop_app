import 'package:flutter_test/flutter_test.dart';
import 'package:swiftdrop_app/core/mock/demo_data.dart';
import 'package:swiftdrop_app/core/mock/mock_backend.dart';
import 'package:swiftdrop_app/features/catalog/data/mock_catalog_repository.dart';
import 'package:swiftdrop_app/features/orders/data/local_order_repository.dart';
import 'package:swiftdrop_app/features/orders/domain/order.dart';
import 'package:swiftdrop_app/features/tracking/data/simulated_tracking_repository.dart';
import 'package:swiftdrop_app/features/tracking/domain/tracking.dart';

void main() {
  group('OrderStatus', () {
    test('forward transitions follow the timeline and end at terminal states',
        () {
      expect(OrderStatus.placed.next, OrderStatus.confirmed);
      expect(OrderStatus.confirmed.next, OrderStatus.preparing);
      expect(OrderStatus.preparing.next, OrderStatus.onTheWay);
      expect(OrderStatus.onTheWay.next, OrderStatus.delivered);
      expect(OrderStatus.delivered.next, isNull);
      expect(OrderStatus.cancelled.next, isNull);
    });

    test('isActive is false only for terminal states', () {
      expect(OrderStatus.values.where((s) => !s.isActive),
          [OrderStatus.delivered, OrderStatus.cancelled]);
    });
  });

  group('GeoRoute', () {
    test('at(0) is the start and at(1) is the end', () {
      final r =
          GeoRoute(DemoData.storeLocation('s2'), DemoData.customerLocation);
      expect(r.at(0).lat, closeTo(r.start.lat, 1e-9));
      expect(r.at(0).lng, closeTo(r.start.lng, 1e-9));
      expect(r.at(1).lat, closeTo(r.end.lat, 1e-9));
      expect(r.at(1).lng, closeTo(r.end.lng, 1e-9));
    });

    test('values outside 0..1 are clamped', () {
      final r =
          GeoRoute(DemoData.storeLocation('s2'), DemoData.customerLocation);
      expect(r.at(-3).lat, closeTo(r.start.lat, 1e-9));
      expect(r.at(7).lng, closeTo(r.end.lng, 1e-9));
    });
  });

  group('SimulatedTrackingRepository', () {
    late MockBackend backend;
    late LocalOrderRepository orders;
    late SimulatedTrackingRepository tracking;

    setUp(() {
      backend = MockBackend();
      orders = LocalOrderRepository(
          backend, MockCatalogRepository(latency: Duration.zero),
          latency: Duration.zero);
      tracking = SimulatedTrackingRepository(
        backend,
        orders,
        stepDelay: const Duration(milliseconds: 5),
        tick: const Duration(milliseconds: 1),
        ticks: 3,
      );
    });

    test('simulation walks every status and updates the stored order',
        () async {
      final order = await orders.placeOrder(const PlaceOrderRequest(
        storeId: 's2',
        lines: [OrderLine(productId: 's2-p1', quantity: 1)],
        paymentMethod: PaymentMethod.cashOnDelivery,
        address: DeliveryAddress(
            fullName: 'Demo Customer',
            phone: '01000000000',
            street: 'Street',
            building: '1',
            city: 'City'),
      ));
      final updates = await tracking.watch(order.id).toList();
      expect(updates.first.status, OrderStatus.placed);
      expect(updates.last.status, OrderStatus.delivered);
      expect(updates.map((u) => u.status).toSet(),
          containsAll(OrderStatus.timeline));
      expect(updates.last.courierLocation!.lat,
          closeTo(DemoData.customerLocation.lat, 1e-9));
      expect(backend.find(order.id)!.status, OrderStatus.delivered);
    });

    test('a delivered order yields one update and completes', () async {
      final updates = await tracking.watch('SD-1000').toList();
      expect(updates.length, 1);
      expect(updates.single.status, OrderStatus.delivered);
    });
  });
}
