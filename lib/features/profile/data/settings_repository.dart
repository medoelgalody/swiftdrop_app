import '../../../core/storage/preferences.dart';
import '../domain/app_settings.dart';

/// Persists the settings screen's preferences locally. There is no settings
/// endpoint yet, so this works in both demo and API modes.
class SettingsRepository {
  SettingsRepository(this._prefs);

  static const orderNotificationsKey = 'settings.orderNotifications';
  static const promotionalOffersKey = 'settings.promotionalOffers';
  static const darkModeKey = 'settings.darkMode';
  static const languageKey = 'settings.language';

  final PreferencesStore _prefs;

  AppSettings load() => AppSettings(
        orderNotifications: _prefs.getBool(orderNotificationsKey) ?? true,
        promotionalOffers: _prefs.getBool(promotionalOffersKey) ?? false,
        darkMode: _prefs.getBool(darkModeKey) ?? false,
        language: AppLanguage.fromCode(_prefs.getString(languageKey)),
      );

  Future<void> save(AppSettings settings) async {
    await _prefs.setBool(orderNotificationsKey, settings.orderNotifications);
    await _prefs.setBool(promotionalOffersKey, settings.promotionalOffers);
    await _prefs.setBool(darkModeKey, settings.darkMode);
    await _prefs.setString(languageKey, settings.language.code);
  }

  Future<void> reset() async {
    await _prefs.remove(orderNotificationsKey);
    await _prefs.remove(promotionalOffersKey);
    await _prefs.remove(darkModeKey);
    await _prefs.remove(languageKey);
  }
}
