import '../../orders/domain/order.dart';

class GeoPoint {
  const GeoPoint(this.lat, this.lng);
  final double lat;
  final double lng;
}

/// Simple L-shaped "street" route between two points (demo map only).
class GeoRoute {
  GeoRoute(this.start, this.end) : corner = GeoPoint(start.lat, end.lng);
  final GeoPoint start;
  final GeoPoint corner;
  final GeoPoint end;

  List<GeoPoint> get points => [start, corner, end];

  /// Point at fraction [t] (0..1) of the total route length.
  GeoPoint at(double t) {
    final l1 = (corner.lng - start.lng).abs();
    final l2 = (end.lat - corner.lat).abs();
    final total = l1 + l2;
    if (total == 0) return start;
    final d = t.clamp(0.0, 1.0) * total;
    if (d <= l1) {
      final f = l1 == 0 ? 0.0 : d / l1;
      return GeoPoint(start.lat, start.lng + (corner.lng - start.lng) * f);
    }
    final f = l2 == 0 ? 1.0 : (d - l1) / l2;
    return GeoPoint(corner.lat + (end.lat - corner.lat) * f, corner.lng);
  }
}

class TrackingUpdate {
  const TrackingUpdate({
    required this.orderId,
    required this.status,
    required this.storeLocation,
    required this.destination,
    required this.updatedAt,
    this.courierLocation,
    this.courier,
    this.etaMinutes,
  });
  final String orderId;
  final OrderStatus status;
  final GeoPoint storeLocation;
  final GeoPoint destination;
  final GeoPoint? courierLocation;
  final Courier? courier;
  final int? etaMinutes;
  final DateTime updatedAt;
}

/// Real implementation will wrap a SignalR hub; the demo simulates updates.
abstract class TrackingRepository {
  Stream<TrackingUpdate> watch(String orderId);
}
