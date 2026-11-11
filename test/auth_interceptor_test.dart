import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swiftdrop_app/core/api/auth_interceptor.dart';
import 'package:swiftdrop_app/core/auth/token_storage.dart';

class MemStorage implements TokenStorage {
  AuthTokens? t = const AuthTokens('old', 'r1');
  @override
  Future<AuthTokens?> read() async => t;
  @override
  Future<void> save(AuthTokens x) async => t = x;
  @override
  Future<void> clear() async => t = null;
}

/// Fake adapter: protected route returns 401 unless bearer is 'new'; refresh is counted.
class FakeAdapter implements HttpClientAdapter {
  int refreshCalls = 0;
  bool refreshFails = false;
  @override
  void close({bool force = false}) {}
  @override
  Future<ResponseBody> fetch(
      RequestOptions o, Stream<List<int>>? s, Future<void>? c) async {
    ResponseBody json(String b, int code) =>
        ResponseBody.fromString(b, code, headers: {
          Headers.contentTypeHeader: ['application/json']
        });
    if (o.path.endsWith('/auth/refresh-token')) {
      refreshCalls++;
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return refreshFails
          ? json('{}', 401)
          : json('{"accessToken":"new","refreshToken":"r2"}', 200);
    }
    return o.headers['Authorization'] == 'Bearer new'
        ? json('{"ok":true}', 200)
        : json('{}', 401);
  }
}

void main() {
  late MemStorage storage;
  late FakeAdapter adapter;
  late Dio dio;
  var expired = 0;

  setUp(() {
    storage = MemStorage();
    adapter = FakeAdapter();
    expired = 0;
    dio = Dio(BaseOptions(baseUrl: 'http://x'))..httpClientAdapter = adapter;
    final refreshDio = Dio(BaseOptions(baseUrl: 'http://x'))
      ..httpClientAdapter = adapter;
    dio.interceptors.add(AuthInterceptor(
        dio: dio,
        storage: storage,
        refreshDio: refreshDio,
        onSessionExpired: () => expired++));
  });

  test('concurrent 401s trigger exactly one refresh', () async {
    final rs = await Future.wait([dio.get('/a'), dio.get('/b'), dio.get('/c')]);
    expect(rs.every((r) => r.statusCode == 200), isTrue);
    expect(adapter.refreshCalls, 1);
    expect(storage.t!.accessToken, 'new');
  });

  test('failed refresh clears session and does not loop', () async {
    adapter.refreshFails = true;
    await expectLater(dio.get('/a'), throwsA(isA<DioException>()));
    expect(adapter.refreshCalls, 1);
    expect(storage.t, isNull);
    expect(expired, 1);
  });
}
