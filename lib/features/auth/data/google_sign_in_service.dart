import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/errors/app_exception.dart';
import '../../../firebase_options.dart';

/// Wraps the native Google Sign-In flow and returns an ID token that Firebase
/// Authentication can exchange for a Firebase user.
///
/// Android is configured through `android/app/google-services.json` (package
/// name + debug SHA-1 + web OAuth client), so no client identifiers are passed
/// there. iOS needs the OAuth client id from `firebase_options.dart`.
class GoogleSignInService {
  Future<void>? _initialization;

  Future<void> _ensureInitialized() {
    return _initialization ??= _initialize();
  }

  Future<void> _initialize() async {
    final googleSignIn = GoogleSignIn.instance;
    await googleSignIn.initialize(
      clientId: defaultTargetPlatform == TargetPlatform.iOS
          ? DefaultFirebaseOptions.ios.iosClientId
          : null,
    );
  }

  /// Opens the Google account picker and returns a Google ID token.
  ///
  /// Throws an [AppException] with a user-facing message when sign-in is
  /// cancelled, misconfigured, or offline.
  Future<String> getIdToken() async {
    try {
      await _ensureInitialized();
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw AppException(
          ErrorKind.server,
          'Google did not return an ID token. Check that the Google provider '
          'is enabled in Firebase Authentication.',
        );
      }
      return idToken;
    } on AppException {
      rethrow;
    } on GoogleSignInException catch (e) {
      throw _mapError(e);
    } catch (e) {
      throw AppException(
        ErrorKind.unknown,
        'Google sign-in could not be completed. Please try again.',
      );
    }
  }

  Future<void> signOut() async {
    // signOut throws if initialize() never completed, which is harmless here.
    if (_initialization == null) return;
    try {
      await GoogleSignIn.instance.signOut();
    } on GoogleSignInException {
      // Already signed out / native client unavailable.
    }
  }

  AppException _mapError(GoogleSignInException e) {
    return switch (e.code) {
      GoogleSignInExceptionCode.canceled => AppException(
          ErrorKind.unauthorized,
          'Google sign-in was cancelled.',
        ),
      GoogleSignInExceptionCode.interrupted => AppException(
          ErrorKind.unknown,
          'Google sign-in was interrupted. Please try again.',
        ),
      GoogleSignInExceptionCode.clientConfigurationError => AppException(
          ErrorKind.server,
          'Google Sign-In is not configured correctly. Add this app\'s '
          'package name and SHA-1 fingerprint to the Firebase project, then '
          'download a fresh google-services.json.',
        ),
      GoogleSignInExceptionCode.providerConfigurationError => AppException(
          ErrorKind.server,
          'The Google provider is not configured in Firebase Authentication.',
        ),
      GoogleSignInExceptionCode.uiUnavailable => AppException(
          ErrorKind.unknown,
          'Google sign-in cannot be shown right now. Try again in a moment.',
        ),
      _ => AppException(
          ErrorKind.unknown,
          e.description ?? 'Google sign-in failed. Please try again.',
        ),
    };
  }
}
