import 'package:dio/dio.dart';
import '../../app/config/app_config.dart';
import '../auth/token_storage.dart';
import 'auth_interceptor.dart';

BaseOptions _options() => BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Accept': 'application/json'},
    );

Dio buildDio(
    {required TokenStorage storage,
    required void Function() onSessionExpired}) {
  final dio = Dio(_options());
  dio.interceptors.add(AuthInterceptor(
    dio: dio,
    storage: storage,
    refreshDio: Dio(_options()),
    onSessionExpired: onSessionExpired,
  ));
  return dio;
}
