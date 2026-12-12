import 'package:money2/money2.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The app-wide currency, stored in SharedPreferences as an ISO 4217 code.
///
/// The database stores amounts as integer minor units only. Repositories turn
/// them into `Money` with the [Currency] from here, so the currency (and its
/// decimal digits) comes from one place.
///
/// Every currency the app uses is rebuilt with [pattern] and 2 decimal
/// places, so all amounts look the same and a negative amount puts the minus
/// before the symbol (`-₱1,234.56`, not `₱-1,234.56`).
class CurrencySettings {
  CurrencySettings({SharedPreferencesAsync? preferences}) : _preferences = preferences ?? SharedPreferencesAsync();

  static const String _key = 'currency_iso_code';
  static const String defaultIsoCode = 'PHP';

  /// Positive and negative format of every amount: symbol, grouped thousands,
  /// two decimals; negatives start with the minus.
  static const String pattern = 'S#,##0.00;-S#,##0.00';

  /// Decimal places of every amount (and of the minor units in the database).
  static const int decimalDigits = 2;

  final SharedPreferencesAsync _preferences;

  /// The saved currency, or [defaultIsoCode] when none is saved or the saved
  /// code is no longer registered.
  Future<Currency> getCurrency() async {
    final isoCode = await _preferences.getString(_key);
    return (isoCode == null ? null : currencyFor(isoCode)) ?? defaultCurrency;
  }

  Future<void> setCurrency(Currency currency) => _preferences.setString(_key, currency.isoCode);

  static Currency get defaultCurrency => currencyFor(defaultIsoCode)!;

  /// The app's version of the registered currency [isoCode] (its symbol, with
  /// [pattern] and [decimalDigits]), or null when the code isn't registered.
  static Currency? currencyFor(String isoCode) {
    final registered = Currencies().find(isoCode);
    if (registered == null) return null;
    return Currency.create(
      registered.isoCode,
      decimalDigits,
      symbol: registered.symbol,
      pattern: pattern,
      name: registered.name,
      country: registered.country,
      unit: registered.unit,
    );
  }
}
