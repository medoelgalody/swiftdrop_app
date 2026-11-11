import '../../../core/mock/mock_backend.dart';
import '../domain/profile.dart';
import 'profile_store.dart';

class MockProfileRepository implements ProfileRepository {
  MockProfileRepository(this._backend,
      {this.store, this.latency = const Duration(milliseconds: 300)});
  final MockBackend _backend;
  final ProfileStore? store;
  final Duration latency;

  Future<void> _wait() => latency == Duration.zero
      ? Future<void>.value()
      : Future<void>.delayed(latency);

  @override
  Future<UserProfile> getProfile() async {
    await _wait();
    // Login seeds a default profile in the in-memory backend. Prefer the copy
    // saved on this device so edited phone/address details survive restarts.
    final saved = store?.read(_backend.profile.email);
    if (saved != null) _backend.profile = saved;
    return _backend.profile;
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    await _wait();
    _backend.profile = profile;
    await store?.save(profile);
    return profile;
  }
}
