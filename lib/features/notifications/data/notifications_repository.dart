import 'dart:convert';

import '../../../core/storage/preferences.dart';
import '../domain/app_notification.dart';

/// Persists the in-app notification feed on device. The feed is intentionally
/// local: it works in demo mode and does not require a push-notification plugin.
class NotificationsRepository {
  NotificationsRepository(this._prefs);

  static const storageKey = 'notifications.items';

  final PreferencesStore _prefs;

  List<AppNotification> load() {
    final raw = _prefs.getString(storageKey);
    if (raw == null) return [_welcome()];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => AppNotification.fromJson(e.cast<String, Object?>()))
          .whereType<AppNotification>()
          .toList(growable: false);
    } on FormatException {
      return const [];
    }
  }

  Future<void> save(List<AppNotification> items) async {
    await _prefs.setString(
        storageKey, jsonEncode(items.map((e) => e.toJson()).toList()));
  }

  Future<void> reset() => _prefs.remove(storageKey);

  static AppNotification _welcome() => AppNotification(
        id: 'welcome',
        title: 'Welcome to SwiftDrop',
        body: 'Your orders, offers and delivery updates will appear here.',
        createdAt: DateTime.now(),
      );
}
