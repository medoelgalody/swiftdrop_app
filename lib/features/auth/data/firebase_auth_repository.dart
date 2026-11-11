import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';

import '../../../core/errors/app_exception.dart';
import '../domain/auth_repository.dart';
import 'google_sign_in_service.dart';

/// Real authentication backed by Firebase Authentication.
///
/// Email verification is not required to create or use an account: new
/// email/password accounts can sign in right away. Google sign-in uses a
/// popup on web and the native Google Sign-In plugin on Android/iOS.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    fb.FirebaseAuth? auth,
    GoogleSignInService? googleSignIn,
  })  : _auth = auth ?? fb.FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignInService();

  final fb.FirebaseAuth _auth;
  final GoogleSignInService _googleSignIn;

  @override
  bool get usesEmailVerificationLink => true;

  @override
  Future<void> login(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw AppException(
            ErrorKind.unknown, 'Sign-in did not return an account.');
      }
      // Email verification is not required to sign in.
    } on fb.FirebaseAuthException catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<void> signInWithGoogle() async {
    if (kIsWeb) {
      final provider = fb.GoogleAuthProvider()
        ..addScope('email')
        ..setCustomParameters({'prompt': 'select_account'});
      try {
        await _auth.signInWithPopup(provider);
      } on fb.FirebaseAuthException catch (e) {
        throw _mapError(e);
      }
      return;
    }

    // Throws AppException with a friendly message when the user cancels or
    // when the native client is not configured.
    final idToken = await _googleSignIn.getIdToken();
    try {
      final credential = fb.GoogleAuthProvider.credential(idToken: idToken);
      await _auth.signInWithCredential(credential);
    } on fb.FirebaseAuthException catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<void> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw AppException(
            ErrorKind.unknown, 'The account could not be created.');
      }
      final name = fullName.trim();
      if (name.isNotEmpty) {
        await user.updateDisplayName(name);
      }
      // Email verification is not required: the account is usable right away.
    } on fb.FirebaseAuthException catch (e) {
      throw _mapError(e);
    }
  }

  /// In link mode [otp] is ignored: the method reloads the signed-in account
  /// and succeeds only after the emailed link was opened.
  @override
  Future<void> confirmEmail(String email, String otp) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw AppException(ErrorKind.unauthorized,
          'Your session expired. Log in and verify again.');
    }
    try {
      await user.reload();
    } on fb.FirebaseAuthException catch (e) {
      throw _mapError(e);
    }
    if (!(_auth.currentUser?.emailVerified ?? false)) {
      throw AppException(
        ErrorKind.validation,
        'Email not verified yet. Open the link we sent to '
        '${user.email ?? email}, then try again.',
      );
    }
    // Verification is done; make the user log in with the new account.
    await _auth.signOut();
  }

  @override
  Future<void> resendOtp(String email) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw AppException(ErrorKind.unauthorized,
          'Your session expired. Log in and try again.');
    }
    try {
      await user.sendEmailVerification();
    } on fb.FirebaseAuthException catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<void> forgotPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on fb.FirebaseAuthException catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    // Firebase resets passwords through the emailed link; there is no OTP
    // exchange. Trigger the email so a future forgot-password screen works.
    await forgotPassword(email);
  }

  @override
  Future<void> logout() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
  }

  @override
  Future<bool> hasSession() async {
    final user = _auth.currentUser;
    if (user == null) return false;

    try {
      await user.reload();
    } catch (_) {
      // Offline: trust the cached account instead of forcing a logout.
      return true;
    }

    final current = _auth.currentUser;
    if (current == null) return false;
    if (current.emailVerified || _isGoogleAccount(current)) return true;

    // An unverified email/password sign-up must not count as a session.
    await _auth.signOut();
    return false;
  }

  bool _isGoogleAccount(fb.User user) =>
      user.providerData.any((p) => p.providerId == 'google.com');

  AppException _mapError(fb.FirebaseAuthException e) {
    return switch (e.code) {
      'invalid-email' =>
        AppException(ErrorKind.validation, 'Enter a valid email address.'),
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' =>
        AppException(ErrorKind.unauthorized, 'Invalid email or password.'),
      'user-disabled' =>
        AppException(ErrorKind.forbidden, 'This account has been disabled.'),
      'email-already-in-use' => AppException(
          ErrorKind.conflict, 'An account with this email already exists.'),
      'weak-password' => AppException(ErrorKind.validation,
          'Password is too weak. Use at least 8 characters.'),
      'too-many-requests' => AppException(ErrorKind.rateLimited,
          'Too many attempts. Please wait and try again.'),
      'network-request-failed' => AppException(
          ErrorKind.network, 'Cannot reach Firebase. Check your connection.'),
      'operation-not-allowed' => AppException(ErrorKind.forbidden,
          'This sign-in method is not enabled in Firebase.'),
      'configuration-not-found' => AppException(
          ErrorKind.server,
          'Firebase Authentication is not set up for this project yet. '
          'Enable Email/Password and Google in the Firebase Console.'),
      'invalid-api-key' => AppException(ErrorKind.server,
          'Firebase rejected the API key. Re-download the Firebase config.'),
      'app-not-authorized' => AppException(
          ErrorKind.forbidden,
          'This app is not authorized for Firebase Authentication. Check the '
          'package name and SHA-1 in the Firebase project settings.'),
      'unauthorized-domain' => AppException(
          ErrorKind.forbidden,
          'This domain is not authorized for Firebase sign-in. Add it under '
          'Authentication → Settings → Authorized domains.'),
      'account-exists-with-different-credential' => AppException(
          ErrorKind.conflict,
          'An account already exists for this email with a different '
          'sign-in method.'),
      'popup-closed-by-user' ||
      'cancelled-popup-request' ||
      'web-context-cancelled' =>
        AppException(ErrorKind.unauthorized, 'Google sign-in was cancelled.'),
      _ => AppException(ErrorKind.unknown,
          e.message ?? 'Authentication failed. Please try again.'),
    };
  }
}
