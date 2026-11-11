import 'order.dart';

abstract class OrderRepository {
  Future<List<Order>> getOrders();
  Future<Order> getOrder(String id);
  Future<Order> placeOrder(PlaceOrderRequest request);
  Future<Order> cancelOrder(String id);
}
