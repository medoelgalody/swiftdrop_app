/// Central endpoint map. Paths are CANDIDATES from the project brief and must
/// be verified against the real SwiftDrop controllers (see docs/API_INTEGRATION.md).
/// Paths are relative to AppConfig.apiBaseUrl (which already ends in /api).
class ApiEndpoints {
  static const register = '/auth/register';
  static const confirmEmail = '/auth/confirm-email';
  static const resendOtp = '/auth/resend-otp';
  static const login = '/auth/login';
  static const googleSignIn = '/auth/google';
  static const forgotPassword = '/auth/forgot-password';
  static const resetPassword = '/auth/reset-password';
  static const changePassword = '/auth/change-password';
  static const refreshToken = '/auth/refresh-token';
}
