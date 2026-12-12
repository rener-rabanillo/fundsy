import 'package:material_ui/material_ui.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/settings/currency_settings.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';

const walletId = '01936f4e-0000-7000-8000-000000000001';
const cardId = '01936f4e-0000-7000-8000-000000000002';
const savingsAssetId = '01936f4e-0000-7000-8000-000000000003';
const loanId = '01936f4e-0000-7000-8000-000000000004';
const bankId = '01936f4e-0000-7000-8000-000000000005';
const foodId = '01936f4e-0000-7000-8000-0000000000a1';
const salaryId = '01936f4e-0000-7000-8000-0000000000a2';

const color = Color(0xFF1C0F8A);

/// The app currency used in tests: the CurrencySettings default (PHP).
final Currency currency = CurrencySettings.defaultCurrency;

/// Money in [currency] from minor units, e.g. `php(1250)` is ₱12.50.
Money php(int minorUnits) => Money.fromIntWithCurrency(minorUnits, currency);

CashAccount wallet({bool isClosed = false}) =>
    CashAccount(id: walletId, name: 'Wallet', icon: 'ic_wallet', color: color, balance: php(0), isClosed: isClosed);

CashAccount bank() => CashAccount(id: bankId, name: 'Bank', icon: 'ic_bank', color: color, balance: php(0));

CreditAccount card() => CreditAccount(
  id: cardId,
  name: 'Card',
  icon: 'ic_creditcard',
  color: color,
  balance: php(0),
  creditLimit: php(5000000),
  statementDay: 15,
  paymentGracePeriod: 21,
);

CashAccount savingsAsset() => CashAccount(
  id: savingsAssetId,
  type: AccountType.asset,
  name: 'Time deposit',
  icon: 'ic_savings',
  color: color,
  balance: php(0),
);

Category food() =>
    const Category(id: foodId, type: CategoryType.expense, name: 'Food', icon: 'ic_food', color: color, isHidden: false);

Category salary() => const Category(
  id: salaryId,
  type: CategoryType.income,
  name: 'Salary',
  icon: 'ic_income',
  color: color,
  isHidden: false,
);
