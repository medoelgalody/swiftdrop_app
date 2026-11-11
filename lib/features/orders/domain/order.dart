// Pure Dart domain model (no Flutter imports).

enum OrderStatus {
  placed('Order placed'),
  confirmed('Confirmed'),
  preparing('Preparing'),
  onTheWay('On the way'),
  delivered('Delivered'),
  cancelled('Cancelled');

  const OrderStatus(this.label);
  final String label;

  /// Still in progress (not a terminal state).
  bool get isActive =>
      this != OrderStatus.delivered && this != OrderStatus.cancelled;

  /// Next valid forward transition, or null for terminal states.
  /// The real backend owns these rules; this mirrors them for the demo only.
  OrderStatus? get next => switch (this) {
        OrderStatus.placed => OrderStatus.confirmed,
        OrderStatus.confirmed => OrderStatus.preparing,
        OrderStatus.preparing => OrderStatus.onTheWay,
        OrderStatus.onTheWay => OrderStatus.delivered,
        _ => null,
      };

  static const List<OrderStatus> timeline = [
    OrderStatus.placed,
    OrderStatus.confirmed,
    OrderStatus.preparing,
    OrderStatus.onTheWay,
    OrderStatus.delivered,
  ];
}

enum PaymentMethod {
  cashOnDelivery(
      'Cash on Delivery', 'Pay the courier in cash when your order arrives'),
  card('Card (demo)', 'Simulated card payment. Nothing is charged'),
  wallet('Wallet (demo)', 'Simulated wallet payment. Nothing is charged');

  const PaymentMethod(this.label, this.description);
  final String label;
  final String description;
}

class DeliveryAddress {
  const DeliveryAddress({
    required this.fullName,
    required this.phone,
    required this.street,
    required this.building,
    required this.city,
    this.notes = '',
  });
  final String fullName;
  final String phone;
  final String street;
  final String building;
  final String city;
  final String notes;

  String get oneLine => '$street, $building, $city';
}

class OrderItem {
  const OrderItem({
    required this.productId,
    required this.name,
    required this.emoji,
    required this.unitPrice,
    required this.quantity,
  });
  final String productId;
  final String name;
  final String emoji;
  final double unitPrice;
  final int quantity;
  double get lineTotal => unitPrice * quantity;
}

class Courier {
  const Courier(
      {required this.name,
      required this.vehicle,
      required this.rating,
      required this.plate});
  final String name;
  final String vehicle;
  final double rating;
  final String plate;
}

/// What the client sends: product ids + quantities only. Prices and totals are
/// computed by the server (or mock repo), never trusted from the client.
class OrderLine {
  const OrderLine({required this.productId, required this.quantity});
  final String productId;
  final int quantity;
}

class PlaceOrderRequest {
  const PlaceOrderRequest({
    required this.storeId,
    required this.lines,
    required this.paymentMethod,
    required this.address,
  });
  final String storeId;
  final List<OrderLine> lines;
  final PaymentMethod paymentMethod;
  final DeliveryAddress address;
}

class Order {
  const Order({
    required this.id,
    required this.storeId,
    required this.storeName,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.status,
    required this.paymentMethod,
    required this.address,
    required this.createdAt,
    required this.statusTimes,
    this.courier,
  });

  final String id;
  final String storeId;
  final String storeName;
  final List<OrderItem> items;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final OrderStatus status;
  final PaymentMethod paymentMethod;
  final DeliveryAddress address;
  final DateTime createdAt;
  final Map<OrderStatus, DateTime> statusTimes;
  final Courier? courier;

  /// Demo rule: only before the store confirms. The real API decides.
  bool get canCancel => status == OrderStatus.placed;
  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);

  String get itemsSummary =>
      items.map((i) => '${i.quantity}× ${i.name}').join(', ');

  Order copyWith(
          {OrderStatus? status,
          Map<OrderStatus, DateTime>? statusTimes,
          Courier? courier}) =>
      Order(
        id: id,
        storeId: storeId,
        storeName: storeName,
        items: items,
        subtotal: subtotal,
        deliveryFee: deliveryFee,
        total: total,
        status: status ?? this.status,
        paymentMethod: paymentMethod,
        address: address,
        createdAt: createdAt,
        statusTimes: statusTimes ?? this.statusTimes,
        courier: courier ?? this.courier,
      );
}
