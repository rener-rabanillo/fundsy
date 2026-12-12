import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/accounts/domain/usecases/get_net_worth.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/fixtures.dart';

CashAccount cash(String id, int balance, {AccountType type = AccountType.cash, bool isClosed = false}) =>
    CashAccount(id: id, type: type, name: id, icon: 'i', color: color, balance: php(balance), isClosed: isClosed);

CreditAccount credit(String id, int balance) => CreditAccount(
  id: id,
  name: id,
  icon: 'i',
  color: color,
  balance: php(balance),
  creditLimit: php(100000),
  statementDay: 15,
  paymentGracePeriod: 21,
);

void main() {
  late FakeAccountRepository repository;

  setUp(() => repository = FakeAccountRepository());

  Future<void> add(List<Account> accounts) async {
    for (final account in accounts) {
      await repository.add(account);
    }
  }

  test('is zero without accounts', () async {
    final result = await GetNetWorth(repository)(currency: currency);

    expect(result.assets, php(0));
    expect(result.liabilities, php(0));
    expect(result.netWorth, php(0));
  });

  test('adds positive balances to assets and owed balances to liabilities, on and off budget', () async {
    await add([
      cash('wallet', 50000),
      cash('house', 1000000, type: AccountType.asset),
      credit('card', -20000),
      cash('closed', 1000, isClosed: true),
    ]);

    final result = await GetNetWorth(repository)(currency: currency);

    expect(result.assets, php(1051000));
    expect(result.liabilities, php(20000));
    expect(result.netWorth, php(1031000));
  });

  test('counts each account by the sign of its balance', () async {
    await add([cash('overdrawn', -3000), credit('overpaid', 2000), cash('empty', 0)]);

    final result = await GetNetWorth(repository)(currency: currency);

    expect(result.assets, php(2000));
    expect(result.liabilities, php(3000));
    expect(result.netWorth, php(-1000));
  });
}
