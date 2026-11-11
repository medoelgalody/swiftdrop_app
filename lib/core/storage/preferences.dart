/// Tiny abstraction over local key/value storage.
abstract class PreferencesStore {
  bool? getBool(String key);
  String? getString(String key);
  Set<String> getKeys();

  Future<void> setBool(String key, bool value);
  Future<void> setString(String key, String value);
  Future<void> remove(String key);
  Future<void> clear();
}

/// In-memory implementation used for all local key/value storage.
class MemoryPreferencesStore implements PreferencesStore {
  MemoryPreferencesStore([Map<String, Object>? initial])
      : _values = {...?initial};

  final Map<String, Object> _values;

  @override
  bool? getBool(String key) => _values[key] as bool?;

  @override
  String? getString(String key) => _values[key] as String?;

  @override
  Set<String> getKeys() => _values.keys.toSet();

  @override
  Future<void> setBool(String key, bool value) async {
    _values[key] = value;
  }

  @override
  Future<void> setString(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _values.remove(key);
  }

  @override
  Future<void> clear() async {
    _values.clear();
  }
}
