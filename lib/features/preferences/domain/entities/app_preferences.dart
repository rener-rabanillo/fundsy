enum ThemePreference { system, light, dark }

/// The languages the app is translated into, by locale code.
enum AppLanguage {
  english('en'),
  filipino('fil');

  const AppLanguage(this.code);

  final String code;

  static AppLanguage fromCode(String? code) =>
      values.firstWhere((language) => language.code == code, orElse: () => english);
}

/// The user's app preferences. Stored on the device (SharedPreferences) and
/// synced so they follow the user to another device.
final class AppPreferences {
  const AppPreferences({
    this.theme = ThemePreference.system,
    this.language = AppLanguage.english,
    required this.currencyCode,
    this.notificationsEnabled = true,
  });

  final ThemePreference theme;
  final AppLanguage language;

  /// ISO 4217 code of the app-wide currency.
  final String currencyCode;

  /// Off: no reminder notification is posted (reminders keep their settings).
  final bool notificationsEnabled;

  AppPreferences copyWith({
    ThemePreference? theme,
    AppLanguage? language,
    String? currencyCode,
    bool? notificationsEnabled,
  }) => AppPreferences(
    theme: theme ?? this.theme,
    language: language ?? this.language,
    currencyCode: currencyCode ?? this.currencyCode,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
  );

  /// What is uploaded to the server.
  Map<String, Object?> toSyncPayload() => {
    'theme': theme.name,
    'language': language.code,
    'currency_code': currencyCode,
    'notifications_enabled': notificationsEnabled,
  };

  /// Reads a pulled `preferences` record (the upload payload plus the
  /// server's version). Unknown or missing values keep this one's.
  AppPreferences mergeSyncPayload(Map<String, Object?> payload) => AppPreferences(
    theme: ThemePreference.values.asNameMap()[payload['theme']] ?? theme,
    language: AppLanguage.values.where((language) => language.code == payload['language']).firstOrNull ?? language,
    currencyCode: switch (payload['currency_code']) {
      final String code when code.length == 3 => code,
      _ => currencyCode,
    },
    notificationsEnabled: switch (payload['notifications_enabled']) {
      final bool enabled => enabled,
      final int flag => flag != 0,
      _ => notificationsEnabled,
    },
  );

  @override
  bool operator ==(Object other) =>
      other is AppPreferences &&
      other.theme == theme &&
      other.language == language &&
      other.currencyCode == currencyCode &&
      other.notificationsEnabled == notificationsEnabled;

  @override
  int get hashCode => Object.hash(theme, language, currencyCode, notificationsEnabled);
}
