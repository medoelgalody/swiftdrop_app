import '../../../core/auth/token_storage.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/mock/demo_data.dart';
import '../../../core/mock/mock_backend.dart';
import '../../profile/domain/profile.dart';
import '../domain/auth_repository.dart';

/// DEMO MODE ONLY. In-memory accounts, fake tokens, no network.
/// Demo account: demo@swiftdrop.app / Demo@1234. Demo OTP code: 123456.
class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this._backend, this._storage,
      {this.latency = const Duration(milliseconds: 400)});
  final MockBackend _backend;
  final TokenStorage _storage;
  final Duration latency;

  @override
  bool get usesEmailVerificationLink => false;

  Future<void> _wait() => latency == Duration.zero
      ? Future<void>.value()
      : Future<void>.delayed(latency);
  String _key(String email) => email.trim().toLowerCase();

  @override
  Future<void> login(String email, String password) async {
    await _wait();
    final key = _key(email);
    final user = _backend.users[key];
    if (user == null || user.password != password) {
      throw AppException(ErrorKind.unauthorized, 'Invalid email or password.');
    }
    if (!user.confirmed) {
      throw AppException(
          ErrorKind.forbidden, 'Please verify your email before logging in.');
    }
    _backend.profile = key == DemoData.demoEmail
        ? DemoData.profile
        : UserProfile(
            fullName: user.name,
            email: key,
            phone: '',
            street: '',
            building: '',
            city: '');
    await _storage
        .save(const AuthTokens('demo-access-token', 'demo-refresh-token'));
  }

  @override
  Future<void> signInWithGoogle() async {
    await _wait();
    const key = 'demo.google@gmail.com';
    final user = _backend.users.putIfAbsent(
      key,
      () => MockUser(
          name: 'Google User', password: 'google-oauth', confirmed: true),
    );
    _backend.profile = UserProfile(
        fullName: user.name,
        email: key,
        phone: '',
        street: '',
        building: '',
        city: '');
    await _storage
        .save(const AuthTokens('demo-access-token', 'demo-refresh-token'));
  }

  @override
  Future<void> register(
      {required String fullName,
      required String email,
      required String password}) async {
    await _wait();
    final key = _key(email);
    if (_backend.users.containsKey(key)) {
      throw AppException(
          ErrorKind.conflict, 'An account with this email already exists.');
    }
    // Email verification is not required to create an account: the new
    // account is active and can sign in right away.
    _backend.users[key] =
        MockUser(name: fullName.trim(), password: password, confirmed: true);
  }

  @override
  Future<void> confirmEmail(String email, String otp) async {
    await _wait();
    final user = _backend.users[_key(email)];
    if (user == null)
      throw AppException(ErrorKind.notFound, 'Account not found.');
    if (otp != DemoData.demoOtp)
      throw AppException(ErrorKind.validation, 'Invalid verification code.');
    user.confirmed = true;
  }

  @override
  Future<void> resendOtp(String email) => _wait();

  @override
  Future<void> forgotPassword(String email) => _wait();

  @override
  Future<void> resetPassword(
      {required String email,
      required String otp,
      required String newPassword}) async {
    await _wait();
    final user = _backend.users[_key(email)];
    if (user == null || otp != DemoData.demoOtp) {
      throw AppException(ErrorKind.validation, 'Invalid verification code.');
    }
    user.password = newPassword;
  }

  @override
  Future<void> logout() => _storage.clear();

  @override
  Future<bool> hasSession() async => (await _storage.read()) != null;
}
