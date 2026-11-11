class AuthTokens {
  const AuthTokens(this.accessToken, this.refreshToken);
  final String accessToken;
  final String refreshToken;
}

abstract class TokenStorage {
  Future<AuthTokens?> read();
  Future<void> save(AuthTokens tokens);
  Future<void> clear();
}

/// Non-persistent storage used ONLY in demo mode (fake tokens, nothing sensitive).
class InMemoryTokenStorage implements TokenStorage {
  AuthTokens? _t;
  @override
  Future<AuthTokens?> read() async => _t;
  @override
  Future<void> save(AuthTokens tokens) async => _t = tokens;
  @override
  Future<void> clear() async => _t = null;
}
