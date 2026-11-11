import 'dart:async';
import 'package:dio/dio.dart';
import '../auth/token_storage.dart';
import 'api_endpoints.dart';

/// Attaches the access token and handles 401 with ONE shared refresh.
/// - Concurrent 401s await the same in-flight refresh Future (no duplicate refreshes).
/// - Each request is retried at most once (flagged via extra['retried']).
/// - If refresh fails, the session is cleared and [onSessionExpired] fires.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this.dio,
    required this.storage,
    required this.refreshDio,
    required this.onSessionExpired,
  });

  final Dio dio;
  final Dio
      refreshDio; // separate instance WITHOUT this interceptor, avoids loops
  final TokenStorage storage;
  final void Function() onSessionExpired;
  Future<AuthTokens?>? _refreshing;

  static const _publicPaths = [
    ApiEndpoints.login,
    ApiEndpoints.register,
    ApiEndpoints.confirmEmail,
    ApiEndpoints.resendOtp,
    ApiEndpoints.forgotPassword,
    ApiEndpoints.resetPassword,
    ApiEndpoints.refreshToken,
  ];

  bool _isPublic(RequestOptions o) => _publicPaths.any(o.path.endsWith);

  @override
  Future<void> onRequest(RequestOptions o, RequestInterceptorHandler h) async {
    if (!_isPublic(o)) {
      final t = await storage.read();
      if (t != null) o.headers['Authorization'] = 'Bearer ${t.accessToken}';
    }
    h.next(o);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler h) async {
    final o = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        _isPublic(o) ||
        o.extra['retried'] == true) {
      return h.next(err);
    }
    final tokens = await (_refreshing ??=
        _refresh().whenComplete(() => _refreshing = null));
    if (tokens == null) return h.next(err);
    try {
      o.extra['retried'] = true;
      o.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
      h.resolve(await dio.fetch(o));
    } on DioException catch (e) {
      h.next(e);
    }
  }

  Future<AuthTokens?> _refresh() async {
    final current = await storage.read();
    if (current == null) {
      onSessionExpired();
      return null;
    }
    try {
      // CONTRACT TO VERIFY: request/response property names of refresh-token.
      final res = await refreshDio.post(ApiEndpoints.refreshToken,
          data: {'refreshToken': current.refreshToken});
      final d = res.data as Map<String, dynamic>;
      final t =
          AuthTokens(d['accessToken'] as String, d['refreshToken'] as String);
      await storage.save(t);
      return t;
    } catch (_) {
      await storage.clear();
      onSessionExpired();
      return null;
    }
  }
}
