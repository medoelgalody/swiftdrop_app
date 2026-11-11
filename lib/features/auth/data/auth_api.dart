import 'package:dio/dio.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/auth/token_storage.dart';
import '../../../core/errors/app_exception.dart';
import '../domain/auth_repository.dart';
import 'google_sign_in_service.dart';

/// ALL auth contract assumptions live in this file (payload names + response shape).
/// UNVERIFIED: property names below are guesses until checked against the .NET DTOs.
class AuthApi implements AuthRepository {
  AuthApi(this._dio, this._storage, {GoogleSignInService? googleSignIn})
      : _googleSignIn = googleSignIn ?? GoogleSignInService();
  final Dio _dio;
  final TokenStorage _storage;
  final GoogleSignInService _googleSignIn;

  @override
  bool get usesEmailVerificationLink => false;

  Future<T> _guard<T>(Future<T> Function() f) async {
    try {
      return await f();
    } on DioException catch (e) {
      throw AppException.fromDio(e);
    }
  }

  @override
  Future<void> login(String email, String password) => _guard(() async {
        final r = await _dio.post(ApiEndpoints.login,
            data: {'email': email, 'password': password});
        final d = r.data as Map<String, dynamic>;
        await _storage.save(AuthTokens(
            d['accessToken'] as String, d['refreshToken'] as String));
      });

  @override
  Future<void> signInWithGoogle() => _guard(() async {
        final idToken = await _googleSignIn.getIdToken();
        final r = await _dio
            .post(ApiEndpoints.googleSignIn, data: {'idToken': idToken});
        final d = r.data as Map<String, dynamic>;
        await _storage.save(AuthTokens(
            d['accessToken'] as String, d['refreshToken'] as String));
      });

  @override
  Future<void> register(
          {required String fullName,
          required String email,
          required String password}) =>
      _guard(() => _dio.post(ApiEndpoints.register,
          data: {'fullName': fullName, 'email': email, 'password': password}));

  @override
  Future<void> confirmEmail(String email, String otp) => _guard(() =>
      _dio.post(ApiEndpoints.confirmEmail, data: {'email': email, 'otp': otp}));

  @override
  Future<void> resendOtp(String email) =>
      _guard(() => _dio.post(ApiEndpoints.resendOtp, data: {'email': email}));

  @override
  Future<void> forgotPassword(String email) => _guard(
      () => _dio.post(ApiEndpoints.forgotPassword, data: {'email': email}));

  @override
  Future<void> resetPassword(
          {required String email,
          required String otp,
          required String newPassword}) =>
      _guard(() => _dio.post(ApiEndpoints.resetPassword,
          data: {'email': email, 'otp': otp, 'newPassword': newPassword}));

  @override
  Future<void> logout() => _storage.clear();

  @override
  Future<bool> hasSession() async => (await _storage.read()) != null;
}
