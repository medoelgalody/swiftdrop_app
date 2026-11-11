import 'dart:convert';
import 'dart:typed_data';

import '../../../core/storage/preferences.dart';

/// Stores profile photos on the device, keyed by account email.
///
/// The real profile API has no upload endpoint yet, so the image is kept as a
/// compact base64 string in local preferences. This keeps the feature working
/// in demo and API modes and across app restarts.
class ProfilePhotoStore {
  ProfilePhotoStore(this._prefs);

  static const _keyPrefix = 'profile.photo.';

  final PreferencesStore _prefs;

  String _key(String email) => '$_keyPrefix${email.trim().toLowerCase()}';

  Uint8List? read(String email) {
    final raw = _prefs.getString(_key(email));
    if (raw == null || raw.isEmpty) return null;
    try {
      final bytes = base64Decode(raw);
      return bytes.isEmpty ? null : bytes;
    } on FormatException {
      return null;
    }
  }

  Future<void> save(String email, Uint8List bytes) =>
      _prefs.setString(_key(email), base64Encode(bytes));

  Future<void> remove(String email) => _prefs.remove(_key(email));

  /// Used by "Reset demo data" so no photos from previous demo accounts linger.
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
