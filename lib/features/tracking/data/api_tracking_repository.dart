import '../../../core/errors/app_exception.dart';
import '../domain/tracking.dart';

/// Real implementation will connect to the SignalR hub (URL, auth and event
/// payloads still unknown). Fails loudly; never simulates in production mode.
class ApiTrackingRepository implements TrackingRepository {
  @override
  Stream<TrackingUpdate> watch(String orderId) => Stream.error(AppException(
      ErrorKind.unknown, 'Live tracking (SignalR) is not integrated yet.'));
}
