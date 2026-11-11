import '../../../core/errors/app_exception.dart';
import '../domain/profile.dart';

/// Real API implementation: NOT integrated yet. See docs/API_INTEGRATION.md.
class ApiProfileRepository implements ProfileRepository {
  static final _err =
      AppException(ErrorKind.unknown, 'The profile API is not integrated yet.');

  @override
  Future<UserProfile> getProfile() => Future.error(_err);
  @override
  Future<UserProfile> updateProfile(UserProfile profile) => Future.error(_err);
}
