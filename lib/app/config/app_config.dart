/// Single source of truth for environment configuration.
/// Values come from --dart-define / --dart-define-from-file.
class AppConfig {
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL',
      defaultValue: 'http://10.0.2.2:5039/api');

  static const _mockRequested = bool.fromEnvironment('USE_MOCK');
  // `dart.vm.product` is true only in release builds.
  static const _isRelease = bool.fromEnvironment('dart.vm.product');

  /// Demo (mock) mode. OFF by default, and ALWAYS off in release builds,
  /// even if USE_MOCK=true is passed, so fake data can never ship by accident.
  static const useMock = _mockRequested && !_isRelease;

  /// Firebase Authentication is the default auth backend in real (non-demo)
  /// mode. Set USE_FIREBASE_AUTH=false to fall back to the legacy .NET auth
  /// endpoints (see AuthApi) instead.
  static const useFirebaseAuth = bool.fromEnvironment(
    'USE_FIREBASE_AUTH',
    defaultValue: true,
  );
}
