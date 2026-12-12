import 'package:flutter_test/flutter_test.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/accounts/domain/usecases/add_account.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/fixtures.dart';

LoanAccount loan({
  Money? principal,
  int term = 12,
  Frequency cycle = Frequency.monthly,
  SemiMonthlyDays? days,
  String rate = '8',
}) => LoanAccount(
  id: loanId,
  name: 'Loan',
  icon: 'ic_bank',
  color: color,
  balance: php(0),
  principalAmount: principal ?? php(1000000),
  initialDate: DateTime(2026, 1, 1),
  annualContractualRate: Fixed.parse(rate, decimalDigits: 2),
  loanTermInMonths: term,
  paymentCycle: cycle,
  semiMonthlyDays: days,
);

CreditAccount credit({int limit = 1000, int statement = 15, int grace = 21}) => CreditAccount(
  id: cardId,
  name: 'Card',
  icon: 'i',
  color: color,
  balance: php(0),
  creditLimit: php(limit),
  statementDay: statement,
  paymentGracePeriod: grace,
);

CashAccount withInterest({String rate = '1', Frequency payout = Frequency.monthly, String categoryId = salaryId}) =>
    CashAccount(
      id: bankId,
      name: 'Bank',
      icon: 'ic_bank',
      color: color,
      balance: php(0),
      earnedInterest: EarnedInterest(
        annualInterestRate: Fixed.parse(rate, decimalDigits: 2),
        withholdingTax: Fixed.parse('20', decimalDigits: 0),
        requiredDailyBalance: php(0),
        dayCountConvention: DayCountConvention.actual365,
        payoutCycle: payout,
        startDate: DateTime(2026, 1, 1),
        categoryId: categoryId,
      ),
    );

void main() {
  late FakeAccountRepository repository;
  late AddAccount addAccount;

  setUp(() {
    repository = FakeAccountRepository();
    addAccount = AddAccount(repository);
  });

  test('adds a valid account with its opening balance', () async {
    await addAccount(wallet(), openingBalance: php(125000));
    expect(repository.accounts[walletId], isNotNull);
    expect(repository.openingBalances[walletId], php(125000));
  });

  test('an opening balance is optional', () async {
    await addAccount(wallet());
    expect(repository.openingBalances[walletId], isNull);
  });

  test('rejects a blank name', () async {
    await expectLater(
      addAccount(CashAccount(id: walletId, name: '  ', icon: 'ic_wallet', color: color, balance: php(0))),
      throwsArgumentError,
    );
    expect(repository.calls, isEmpty);
  });

  test('rejects a cash entity typed as credit', () async {
    await expectLater(
      addAccount(
        CashAccount(id: walletId, type: AccountType.credit, name: 'X', icon: 'i', color: color, balance: php(0)),
      ),
      throwsArgumentError,
    );
  });

  group('opening balance sign', () {
    test('cash and asset cannot start negative', () async {
      await expectLater(addAccount(wallet(), openingBalance: php(-1)), throwsArgumentError);
      await expectLater(addAccount(savingsAsset(), openingBalance: php(-1)), throwsArgumentError);
    });

    test('loans and liabilities cannot start positive', () async {
      await expectLater(addAccount(loan(), openingBalance: php(1)), throwsArgumentError);
      await addAccount(loan(), openingBalance: php(-1000000));
      expect(repository.calls, ['add']);
    });

    test('credit accounts may start either way', () async {
      await addAccount(card(), openingBalance: php(-500));
      await addAccount(card(), openingBalance: php(500));
      expect(repository.calls, ['add', 'add']);
    });
  });

  test('credit: rejects a non-positive limit and out-of-range days', () async {
    await expectLater(addAccount(credit(limit: 0)), throwsArgumentError);
    await expectLater(addAccount(credit(statement: 32)), throwsArgumentError);
    await expectLater(addAccount(credit(grace: 0)), throwsArgumentError);
  });

  group('loan details', () {
    test('rejects invalid principal, term, rate and cycle', () async {
      await expectLater(addAccount(loan(principal: php(0))), throwsArgumentError);
      await expectLater(addAccount(loan(term: 0)), throwsArgumentError);
      await expectLater(addAccount(loan(rate: '101')), throwsArgumentError);
      await expectLater(addAccount(loan(cycle: Frequency.daily)), throwsArgumentError);
    });

    test('semi-monthly needs two ordered days, other cycles need none', () async {
      await expectLater(addAccount(loan(cycle: Frequency.semiMonthly)), throwsArgumentError);
      await expectLater(
        addAccount(loan(cycle: Frequency.semiMonthly, days: const SemiMonthlyDays(30, 15))),
        throwsArgumentError,
      );
      await expectLater(addAccount(loan(days: const SemiMonthlyDays(1, 15))), throwsArgumentError);
      await addAccount(loan(cycle: Frequency.semiMonthly, days: const SemiMonthlyDays(15, 30)));
      expect(repository.calls, ['add']);
    });
  });

  group('earned interest', () {
    test('accepts valid settings', () async {
      await addAccount(withInterest());
      expect(repository.calls, ['add']);
    });

    test('rejects a weekly payout, a bad rate or a missing category', () async {
      await expectLater(addAccount(withInterest(payout: Frequency.weekly)), throwsArgumentError);
      await expectLater(addAccount(withInterest(rate: '-1')), throwsArgumentError);
      await expectLater(addAccount(withInterest(categoryId: '')), throwsArgumentError);
    });
  });
}
