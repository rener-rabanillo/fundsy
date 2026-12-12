import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:money2/money2.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/test_database.dart';

const _liabilityId = '01936f4e-0000-7000-8000-000000000006';

CashAccount _interestBank() => CashAccount(
  id: bankId,
  name: 'Savings',
  icon: 'ic_bank',
  color: color,
  balance: php(0),
  earnedInterest: EarnedInterest(
    annualInterestRate: Fixed.parse('2.5'),
    withholdingTax: Fixed.parse('20'),
    requiredDailyBalance: php(1000000),
    dayCountConvention: DayCountConvention.actual365,
    payoutCycle: Frequency.monthly,
    startDate: DateTime(2026, 1, 1),
    categoryId: salaryId,
  ),
);

LiabilityAccount _liability() => LiabilityAccount(
  id: _liabilityId,
  name: 'Owed to Mom',
  icon: 'ic_people',
  color: color,
  balance: php(0),
  dueDate: DateTime(2027, 3, 1),
);

LoanAccount _loan() => LoanAccount(
  id: loanId,
  name: 'Car loan',
  icon: 'ic_car',
  color: color,
  balance: php(0),
  principalAmount: php(50000000),
  initialDate: DateTime(2026, 1, 15),
  annualContractualRate: Fixed.parse('12'),
  loanTermInMonths: 36,
  paymentCycle: Frequency.semiMonthly,
  semiMonthlyDays: const SemiMonthlyDays(15, 31),
);

void main() {
  late TestStore store;

  setUp(() async {
    store = TestStore();
    await store.categories.add(food());
    await store.categories.add(salary());
  });

  tearDown(() => store.close());

  test('every subtype round-trips with its details and a signed opening balance', () async {
    await store.accounts.add(wallet(), openingBalance: php(150000), openingDate: DateTime(2026, 12, 1, 8));
    await store.accounts.add(_interestBank());
    await store.accounts.add(card(), openingBalance: php(-200000));
    await store.accounts.add(savingsAsset(), openingBalance: php(1000000));
    await store.accounts.add(_liability(), openingBalance: php(-500000));
    await store.accounts.add(_loan(), openingBalance: php(-50000000), openingDate: DateTime(2026, 1, 15));

    final byId = {for (final account in await store.accounts.getAll()) account.id: account};
    expect(byId[walletId]!.balance, php(150000));
    expect(byId[cardId]!.balance, php(-200000));
    expect(byId[savingsAssetId]!.balance, php(1000000));
    expect(byId[_liabilityId]!.balance, php(-500000));
    expect(byId[loanId]!.balance, php(-50000000));
    expect(byId[bankId]!.balance, php(0), reason: 'a zero opening balance writes no transaction');

    final interest = (byId[bankId] as CashAccount).earnedInterest!;
    expect(interest.annualInterestRate, Fixed.parse('2.5'));
    expect(interest.requiredDailyBalance, php(1000000));
    expect(interest.categoryId, salaryId);
    expect((byId[cardId] as CreditAccount).creditLimit, php(5000000));
    expect((byId[_liabilityId] as LiabilityAccount).dueDate, DateTime(2027, 3, 1));
    final loan = byId[loanId] as LoanAccount;
    expect((loan.principalAmount, loan.loanTermInMonths), (php(50000000), 36));
    expect(loan.semiMonthlyDays, const SemiMonthlyDays(15, 31));
    expect(byId[savingsAssetId]!.isOnBudget, isFalse);

    final opening = (await store.transactions.getAll(accountId: walletId)).single;
    expect(opening.kind, TransactionKind.openingBalance);
    expect(opening.occurredAt, DateTime(2026, 12, 1, 8));
    expect(await store.count('transactions'), 5);
    expect(await store.pendingOperation('account', loanId), 'insert');
  });

  test('getAll lists open accounts first, then by name ignoring case', () async {
    await store.accounts.add(wallet());
    await store.accounts.add(bank());
    await store.accounts.add(card());
    await store.accounts.close(bankId, true);

    expect((await store.accounts.getAll()).map((account) => account.name), ['Card', 'Wallet', 'Bank']);
  });

  test('update changes details but never the balance; a type change is rejected', () async {
    await store.accounts.add(wallet(), openingBalance: php(5000));
    await store.accounts.update(
      CashAccount(id: walletId, name: 'Pocket', icon: 'ic_wallet', color: color, balance: php(999999)),
    );

    final updated = (await store.accounts.getById(walletId))!;
    expect(updated.name, 'Pocket');
    expect(updated.balance, php(5000));
    await expectLater(
      () => store.accounts.update(
        CashAccount(id: walletId, type: AccountType.asset, name: 'X', icon: 'i', color: color, balance: php(0)),
      ),
      throwsA(isA<RuleViolationException>()),
    );
    await expectLater(() => store.accounts.update(bank()), throwsStateError);
  });

  test('close and reopen', () async {
    await store.accounts.add(wallet());
    await store.accounts.close(walletId, true);
    expect((await store.accounts.getById(walletId))!.isClosed, isTrue);
    await store.accounts.close(walletId, false);
    expect((await store.accounts.getById(walletId))!.isClosed, isFalse);
  });

  test('delete removes the account with its opening balance and details', () async {
    await store.accounts.add(card(), openingBalance: php(-1000));
    await store.accounts.delete(cardId);

    expect(await store.accounts.getById(cardId), isNull);
    expect(await store.count('transactions'), 0);
    expect(await store.count('credit_accounts'), 0);
    expect(await store.pendingOperation('account', cardId), isNull, reason: 'never synced, so nothing to send');
  });

  test('delete is blocked by other transactions', () async {
    await store.accounts.add(wallet(), openingBalance: php(1000));
    await store.transactions.add(
      Transaction(
        id: '01936f4e-0000-7000-8000-0000000000c1',
        accountId: walletId,
        categoryId: foodId,
        occurredAt: DateTime(2026, 12, 9),
        description: 'Lunch',
        side: EntrySide.debit,
        amount: php(500),
      ),
    );

    await expectLater(() => store.accounts.delete(walletId), throwsA(isA<DependencyException>()));
    expect(await store.accounts.getById(walletId), isNotNull);
  });

  test('a category used for earned interest can’t be deleted', () async {
    await store.accounts.add(_interestBank());
    await expectLater(() => store.categories.delete(salaryId), throwsA(isA<DependencyException>()));
  });
}
