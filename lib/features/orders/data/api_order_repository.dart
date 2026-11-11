import '../../../core/errors/app_exception.dart';
import '../domain/order.dart';
import '../domain/order_repository.dart';

/// Real API implementation: NOT integrated yet. See docs/API_INTEGRATION.md.
class ApiOrderRepository implements OrderRepository {
  static final _err =
      AppException(ErrorKind.unknown, 'The orders API is not integrated yet.');

  @override
  Future<List<Order>> getOrders() => Future.error(_err);
  @override
  Future<Order> getOrder(String id) => Future.error(_err);
  @override
  Future<Order> placeOrder(PlaceOrderRequest request) => Future.error(_err);
  @override
  Future<Order> cancelOrder(String id) => Future.error(_err);
}
