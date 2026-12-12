import 'package:shared_preferences/shared_preferences.dart';
import 'package:fundsy/core/settings/currency_settings.dart';
import 'package:fundsy/features/preferences/domain/entities/app_preferences.dart';

/// The preferences in SharedPreferences. The currency keeps the key
/// [CurrencySettings] has always used.
class PreferencesLocalDatasource {
  PreferencesLocalDatasource({SharedPreferencesAsync? preferences, CurrencySettings? currency})
    : _preferences = preferences ?? SharedPreferencesAsync(),
      _currency = currency ?? CurrencySettings(preferences: preferences);

  static const String _themeKey = 'preference_theme';
  static const String _languageKey = 'preference_language';
  static const String _notificationsKey = 'preference_notifications_enabled';

  final SharedPreferencesAsync _preferences;
  final CurrencySettings _currency;

  Future<AppPreferences> read() async {
    final theme = await _preferences.getString(_themeKey);
    return AppPreferences(
      theme: ThemePreference.values.asNameMap()[theme] ?? ThemePreference.system,
      language: AppLanguage.fromCode(await _preferences.getString(_languageKey)),
      currencyCode: (await _currency.getCurrency()).isoCode,
      notificationsEnabled: await _preferences.getBool(_notificationsKey) ?? true,
    );
  }

  Future<void> write(AppPreferences preferences) async {
    await _preferences.setString(_themeKey, preferences.theme.name);
    await _preferences.setString(_languageKey, preferences.language.code);
    await _preferences.setBool(_notificationsKey, preferences.notificationsEnabled);
    final currency = CurrencySettings.currencyFor(preferences.currencyCode);
    if (currency != null) await _currency.setCurrency(currency);
  }

  /// Read by the automation run (also in the background isolate).
  Future<bool> notificationsEnabled() async => await _preferences.getBool(_notificationsKey) ?? true;

  Future<AppLanguage> language() async => AppLanguage.fromCode(await _preferences.getString(_languageKey));
}
