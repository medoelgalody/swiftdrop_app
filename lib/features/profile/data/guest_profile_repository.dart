import '../domain/profile.dart';
import 'profile_store.dart';

/// Profile for a guest session: no account, but edits (name/phone/address)
/// still persist locally on the device.
class GuestProfileRepository implements ProfileRepository {
  GuestProfileRepository(this._store);

  static const guestEmail = 'guest@swiftdrop.app';
  static const _fallback = UserProfile(
    fullName: 'Guest',
    email: guestEmail,
    phone: '',
    street: '',
    building: '',
    city: '',
  );

  final ProfileStore _store;

  @override
  Future<UserProfile> getProfile() async =>
      _store.read(guestEmail) ?? _fallback;

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    await _store.save(profile);
    return profile;
  }
}
