import 'package:flutter_test/flutter_test.dart';
import 'package:swiftdrop_app/core/auth/token_storage.dart';
import 'package:swiftdrop_app/core/errors/app_exception.dart';
import 'package:swiftdrop_app/core/mock/demo_data.dart';
import 'package:swiftdrop_app/core/mock/mock_backend.dart';
import 'package:swiftdrop_app/features/auth/data/mock_auth_repository.dart';
import 'package:swiftdrop_app/features/catalog/data/mock_catalog_repository.dart';
import 'package:swiftdrop_app/features/orders/data/local_order_repository.dart';
import 'package:swiftdrop_app/features/orders/domain/order.dart';

Matcher appError(ErrorKind kind) =>
    throwsA(isA<AppException>().having((e) => e.kind, 'kind', kind));

const _address = DeliveryAddress(
  fullName: 'Demo Customer',
  phone: '01000000000',
  street: '25 Corniche Road',
  building: 'Apt 4B',
  city: 'Alexandria',
);

PlaceOrderRequest _request(String storeId, List<OrderLine> lines) =>
    PlaceOrderRequest(
      storeId: storeId,
      lines: lines,
      paymentMethod: PaymentMethod.cashOnDelivery,
      address: _address,
    );

void main() {
  group('MockCatalogRepository', () {
    final repo = MockCatalogRepository(latency: Duration.zero);

    test('returns all stores and categories', () async {
      expect((await repo.getStores()).length, DemoData.stores.length);
      expect((await repo.getCategories()).length, DemoData.categories.length);
    });

    test('filters by category', () async {
      final stores = await repo.getStores(categoryId: 'groceries');
      expect(stores.map((s) => s.id), unorderedEquals(['s1', 's6']));
    });

    test('search matches store names and product names', () async {
      expect((await repo.getStores(query: 'burger')).map((s) => s.id), ['s2']);
      expect(
          (await repo.getStores(query: 'croissant')).map((s) => s.id), ['s4']);
      expect(await repo.getStores(query: 'zzzz-no-match'), isEmpty);
    });

    test('products are scoped to a store and searchable', () async {
      final all = await repo.getProducts(storeId: 's5');
      expect(all.every((p) => p.storeId == 's5'), isTrue);
      final latte = await repo.getProducts(storeId: 's5', query: 'latte');
      expect(latte.map((p) => p.name),
          containsAll(['Iced Latte', 'Matcha Latte']));
    });

    test('unknown ids throw notFound', () async {
      await expectLater(repo.getStore('nope'), appError(ErrorKind.notFound));
      await expectLater(repo.getProduct('nope'), appError(ErrorKind.notFound));
    });
  });

  group('LocalOrderRepository', () {
    late MockBackend backend;
    late LocalOrderRepository repo;

    setUp(() {
      backend = MockBackend();
      repo = LocalOrderRepository(
          backend, MockCatalogRepository(latency: Duration.zero),
          latency: Duration.zero);
    });

    test('clean start has exactly one delivered seed order', () async {
      final orders = await repo.getOrders();
      expect(orders.length, 1);
      expect(orders.single.id, 'SD-1000');
      expect(orders.single.status, OrderStatus.delivered);
    });

    test('creates an order with server-side totals and lists it first',
        () async {
      final o = await repo.placeOrder(
          _request('s2', const [OrderLine(productId: 's2-p1', quantity: 2)]));
      expect(o.id, 'SD-1001');
      expect(o.subtotal, 240);
      expect(o.deliveryFee, 20);
      expect(o.total, 260);
      expect(o.status, OrderStatus.placed);
      expect((await repo.getOrders()).first.id, o.id);
      expect((await repo.getOrder(o.id)).storeName, 'Burger Lab');
    });

    test(
        'rejects out-of-stock, over-stock, closed-store and below-minimum orders',
        () async {
      await expectLater(
          repo.placeOrder(_request(
              's1', const [OrderLine(productId: 's1-p7', quantity: 1)])),
          appError(ErrorKind.conflict));
      await expectLater(
          repo.placeOrder(_request(
              's4', const [OrderLine(productId: 's4-p6', quantity: 3)])),
          appError(ErrorKind.conflict));
      await expectLater(
          repo.placeOrder(_request(
              's6', const [OrderLine(productId: 's6-p1', quantity: 2)])),
          appError(ErrorKind.validation));
      await expectLater(
          repo.placeOrder(_request(
              's2', const [OrderLine(productId: 's2-p6', quantity: 1)])),
          appError(ErrorKind.validation));
      await expectLater(repo.placeOrder(_request('s2', const [])),
          appError(ErrorKind.validation));
      expect((await repo.getOrders()).length, 1); // nothing was created
    });

    test('cancel works only while the order is "placed"', () async {
      final o = await repo.placeOrder(
          _request('s2', const [OrderLine(productId: 's2-p1', quantity: 1)]));
      expect(o.canCancel, isTrue);
      final cancelled = await repo.cancelOrder(o.id);
      expect(cancelled.status, OrderStatus.cancelled);
      await expectLater(repo.cancelOrder(o.id), appError(ErrorKind.conflict));

      final o2 = await repo.placeOrder(
          _request('s2', const [OrderLine(productId: 's2-p1', quantity: 1)]));
      backend.setStatus(o2.id, OrderStatus.confirmed);
      await expectLater(repo.cancelOrder(o2.id), appError(ErrorKind.conflict));
    });

    test('reset restores the clean demo state', () async {
      await repo.placeOrder(
          _request('s2', const [OrderLine(productId: 's2-p1', quantity: 1)]));
      backend.reset();
      expect((await repo.getOrders()).length, 1);
      final next = await repo.placeOrder(
          _request('s2', const [OrderLine(productId: 's2-p1', quantity: 1)]));
      expect(next.id, 'SD-1001');
    });
  });

  group('MockAuthRepository', () {
    late MockBackend backend;
    late InMemoryTokenStorage storage;
    late MockAuthRepository auth;

    setUp(() {
      backend = MockBackend();
      storage = InMemoryTokenStorage();
      auth = MockAuthRepository(backend, storage, latency: Duration.zero);
    });

    test('demo login creates a session and logout clears it', () async {
      expect(await auth.hasSession(), isFalse);
      await auth.login(DemoData.demoEmail, DemoData.demoPassword);
      expect(await auth.hasSession(), isTrue);
      expect((await storage.read())!.accessToken, 'demo-access-token');
      await auth.logout();
      expect(await auth.hasSession(), isFalse);
    });

    test('wrong credentials are rejected', () async {
      await expectLater(auth.login(DemoData.demoEmail, 'wrong-pass'),
          appError(ErrorKind.unauthorized));
      await expectLater(auth.login('nobody@example.com', 'whatever1'),
          appError(ErrorKind.unauthorized));
      expect(await auth.hasSession(), isFalse);
    });

    test('register -> verify with OTP -> login', () async {
      await auth.register(
          fullName: 'New User',
          email: 'new@example.com',
          password: 'Passw0rd!');
      await expectLater(auth.login('new@example.com', 'Passw0rd!'),
          appError(ErrorKind.forbidden));
      await expectLater(auth.confirmEmail('new@example.com', '000000'),
          appError(ErrorKind.validation));
      await auth.confirmEmail('new@example.com', DemoData.demoOtp);
      await auth.login('new@example.com', 'Passw0rd!');
      expect(backend.profile.fullName, 'New User');
      expect(await auth.hasSession(), isTrue);
    });

    test('duplicate registration is a conflict', () async {
      await expectLater(
        auth.register(
            fullName: 'Dup', email: DemoData.demoEmail, password: 'Passw0rd!'),
        appError(ErrorKind.conflict),
      );
    });
  });
}
