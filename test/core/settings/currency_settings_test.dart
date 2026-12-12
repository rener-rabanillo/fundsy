import 'package:flutter_test/flutter_test.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/settings/currency_settings.dart';

void main() {
  final php = CurrencySettings.defaultCurrency;

  test('PHP with the app pattern and two decimals', () {
    expect(php.isoCode, 'PHP');
    expect(php.decimalDigits, 2);
    expect(php.symbol, Currencies().find('PHP')!.symbol);
  });

  test('negative amounts put the minus before the symbol', () {
    expect(Money.fromIntWithCurrency(-123456, php).toString(), '-₱1,234.56');
    expect(Money.fromIntWithCurrency(123456, php).toString(), '₱1,234.56');
    expect(Money.fromIntWithCurrency(0, php).toString(), '₱0.00');
  });

  test('every currency is forced to two decimals', () {
    final yen = CurrencySettings.currencyFor('JPY')!;
    expect(yen.decimalDigits, 2);
    expect(Money.fromIntWithCurrency(-150, yen).toString(), '-${yen.symbol}1.50');
    expect(CurrencySettings.currencyFor('XXX-not-a-code'), isNull);
  });

  test('amounts typed in forms still parse', () {
    expect(Money.parseWithCurrency('1234.5', php), Money.fromIntWithCurrency(123450, php));
    expect(Money.parseWithCurrency('-1234.5', php), Money.fromIntWithCurrency(-123450, php));
  });
}
