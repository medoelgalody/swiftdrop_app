/// Languages the app currently ships with.
enum AppLanguage {
  english('en'),
  arabic('ar');

  const AppLanguage(this.code);
  final String code;

  static AppLanguage fromCode(String? code) =>
      code == arabic.code ? arabic : english;
}

/// User preferences stored locally on the device.
class AppSettings {
  const AppSettings({
    this.orderNotifications = true,
    this.promotionalOffers = false,
    this.darkMode = false,
    this.language = AppLanguage.english,
  });

  final bool orderNotifications;
  final bool promotionalOffers;
  final bool darkMode;
  final AppLanguage language;

  AppSettings copyWith({
    bool? orderNotifications,
    bool? promotionalOffers,
    bool? darkMode,
    AppLanguage? language,
  }) =>
      AppSettings(
        orderNotifications: orderNotifications ?? this.orderNotifications,
        promotionalOffers: promotionalOffers ?? this.promotionalOffers,
        darkMode: darkMode ?? this.darkMode,
        language: language ?? this.language,
      );

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.orderNotifications == orderNotifications &&
      other.promotionalOffers == promotionalOffers &&
      other.darkMode == darkMode &&
      other.language == language;

  @override
  int get hashCode =>
      Object.hash(orderNotifications, promotionalOffers, darkMode, language);
}
