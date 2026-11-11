import 'package:firebase_auth/firebase_auth.dart' as fb;

import '../../../core/errors/app_exception.dart';
import '../domain/profile.dart';
import 'profile_store.dart';

/// Profile backed by the signed-in Firebase account plus the on-device
/// [ProfileStore] for details Firebase does not know (phone, address).
class FirebaseProfileRepository implements ProfileRepository {
  FirebaseProfileRepository(this._store, {fb.FirebaseAuth? auth})
      : _auth = auth ?? fb.FirebaseAuth.instance;

  final ProfileStore _store;
  final fb.FirebaseAuth _auth;

  @override
  Future<UserProfile> getProfile() async {
    final user = _requireUser();
    final fallback = _fallbackProfile(user);
    return _store.read(fallback.email) ?? fallback;
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    final user = _requireUser();
    final name = profile.fullName.trim();
    if (name.isNotEmpty && name != user.displayName) {
      try {
        await user.updateDisplayName(name);
      } on fb.FirebaseAuthException catch (e) {
        throw AppException(
            ErrorKind.unknown, e.message ?? 'Could not update your name.');
      }
    }
    await _store.save(profile);
    return profile;
  }

  fb.User _requireUser() {
    final user = _auth.currentUser;
    if (user == null) {
      throw AppException(ErrorKind.unauthorized, 'Please log in.');
    }
    return user;
  }

  UserProfile _fallbackProfile(fb.User user) {
    final email = user.email ?? '';
    final displayName = (user.displayName ?? '').trim();
    final fallbackName = email.contains('@') ? email.split('@').first : email;
    return UserProfile(
      fullName: displayName.isNotEmpty ? displayName : fallbackName,
      email: email,
      phone: user.phoneNumber ?? '',
      street: '',
      building: '',
      city: '',
    );
  }
}
