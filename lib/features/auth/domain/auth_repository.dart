abstract class AuthRepository {
  /// True when email confirmation is completed by opening a link (Firebase)
  /// instead of typing a 6-digit code (legacy API).
  bool get usesEmailVerificationLink;

  Future<void> login(String email, String password);
  Future<void> signInWithGoogle();
  Future<void> register(
      {required String fullName,
      required String email,
      required String password});
  Future<void> confirmEmail(String email, String otp);
  Future<void> resendOtp(String email);
  Future<void> forgotPassword(String email);
  Future<void> resetPassword(
      {required String email,
      required String otp,
      required String newPassword});
  Future<void> logout();
  Future<bool> hasSession();
}
