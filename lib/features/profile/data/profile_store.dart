import 'dart:convert';

import '../../../core/storage/preferences.dart';
import '../domain/profile.dart';

/// Persists profile details on the device so phone number and delivery
/// location survive app restarts. Entries are keyed by account email, keeping
/// separate profiles for separate demo accounts.
///
/// The real API stores the profile server-side; this local store is only used
/// by the mock repository until the profile endpoints are integrated.
class ProfileStore {
  ProfileStore(this._prefs);

  static const _keyPrefix = 'profile.data.';

  final PreferencesStore _prefs;

  String _key(String email) => '$_keyPrefix${email.trim().toLowerCase()}';

  UserProfile? read(String email) {
    final raw = _prefs.getString(_key(email));
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final json = decoded.cast<String, Object?>();
      final fullName = json['fullName'];
      final savedEmail = json['email'];
      if (fullName is! String || savedEmail is! String) return null;
      return UserProfile(
        fullName: fullName,
        email: savedEmail,
        phone: json['phone'] as String? ?? '',
        street: json['street'] as String? ?? '',
        building: json['building'] as String? ?? '',
        city: json['city'] as String? ?? '',
      );
    } on FormatException {
      return null;
    }
  }

  Future<void> save(UserProfile profile) => _prefs.setString(
        _key(profile.email),
        jsonEncode({
          'fullName': profile.fullName,
          'email': profile.email,
          'phone': profile.phone,
          'street': profile.street,
          'building': profile.building,
          'city': profile.city,
        }),
      );

  Future<void> remove(String email) => _prefs.remove(_key(email));

  /// Used by "Reset demo data" so profile edits do not linger.
  Future<void> clearAll() async {
    final keys = _prefs
        .getKeys()
        .where((key) => key.startsWith(_keyPrefix))
        .toList(growable: false);
    for (final key in keys) {
      await _prefs.remove(key);
    }
  }
}
