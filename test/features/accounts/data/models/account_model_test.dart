import 'package:flutter_test/flutter_test.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/features/accounts/data/models/models.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';

import '../../../../helpers/fixtures.dart';

/// Shape of an `all_accounts` view row for [model].
Map<String, Object?> viewRow(AccountModel model) => {
  ...model.toAccountRow(),
  'balance': model.balance,
  ...model.toDetailRow()
    ..remove('account_id')
    ..remove('account_type'),
};

Account restore(Account account) => AccountModel.fromMap(viewRow(AccountModel.fromEntity(account))).toEntity(currency);

void expectRoundTrip(Account account) {
  final row = viewRow(AccountModel.fromEntity(account));
  final restored = AccountModel.fromMap(row).toEntity(currency);
  expect(restored.runtimeType, account.runtimeType);
  expect(viewRow(AccountModel.fromEntity(restored)), equals(row));
}

void main() {
  test('balance is read as Money in the app currency', () {
    final restored = AccountModel.fromMap({...viewRow(AccountModel.fromEntity(wallet())), 'balance': 125000})
        .toEntity(currency);

    expect(restored.balance, php(125000));
    expect(restored.balance.currency.isoCode, 'PHP');
  });

  test('cash account without interest round-trips', () {
    expectRoundTrip(wallet());
    final row = viewRow(AccountModel.fromEntity(wallet()));
    expect(row['earned_interest_enabled'], 0);
    expect(row['annual_interest_rate'], isNull);
  });

  test('asset account keeps its type and goes to cash_accounts', () {
    final model = AccountModel.fromEntity(savingsAsset());
    expect(model.type, 'asset');
    expect(model.detailTable, 'cash_accounts');
    expectRoundTrip(savingsAsset());
  });

  test('cash account with earned interest round-trips every field', () {
    final account = CashAccount(
      id: bankId,
      name: 'Bank',
      icon: 'ic_bank',
      color: color,
      balance: php(10327530),
      earnedInterest: EarnedInterest(
        annualInterestRate: Fixed.parse('0.0625', decimalDigits: 4),
        withholdingTax: Fixed.parse('20', decimalDigits: 0),
        requiredDailyBalance: php(1000000),
        dayCountConvention: DayCountConvention.actual365,
        payoutCycle: Frequency.monthly,
        startDate: DateTime(2026, 1, 15),
        categoryId: salaryId,
      ),
    );
    expectRoundTrip(account);

    final restored = restore(account) as CashAccount;
    expect(restored.balance, php(10327530));
    expect(restored.earnedInterest!.requiredDailyBalance, php(1000000));
    expect(restored.earnedInterest!.payoutCycle, Frequency.monthly);
    expect(restored.earnedInterest!.dayCountConvention, DayCountConvention.actual365);
    expect(restored.earnedInterest!.annualInterestRate, Fixed.parse('0.0625', decimalDigits: 4));
    expect(restored.earnedInterest!.startDate, DateTime(2026, 1, 15));
  });

  test('paused earned interest keeps its details', () {
    final interest = EarnedInterest(
      annualInterestRate: Fixed.parse('2.5'),
      withholdingTax: Fixed.parse('20'),
      requiredDailyBalance: php(0),
      dayCountConvention: DayCountConvention.actual360,
      payoutCycle: Frequency.quarterly,
      startDate: DateTime(2026, 3, 1),
      categoryId: salaryId,
      isEnabled: false,
    );
    final account = CashAccount(
      id: bankId,
      name: 'Bank',
      icon: 'ic_bank',
      color: color,
      balance: php(0),
      earnedInterest: interest,
    );
    expectRoundTrip(account);

    final row = viewRow(AccountModel.fromEntity(account));
    expect(row['earned_interest_enabled'], 0);
    final restored = restore(account) as CashAccount;
    expect(restored.isDemandDeposit, isTrue);
    expect(restored.earnedInterestEnabled, isFalse);
    expect(restored.earnedInterest!.payoutCycle, Frequency.quarterly);
    expect(restored.earnedInterest!.dayCountConvention, DayCountConvention.actual360);
  });

  test('credit account round-trips and computes available credit', () {
    expectRoundTrip(card());
    final restored = AccountModel.fromMap({
      ...viewRow(AccountModel.fromEntity(card())),
      'balance': -1250000,
    }).toEntity(currency) as CreditAccount;
    expect(restored.creditLimit, php(5000000));
    expect(restored.availableCredit, php(3750000));
  });

  test('liability account round-trips with and without a due date', () {
    expectRoundTrip(LiabilityAccount(id: loanId, name: 'Owed to Ana', icon: 'ic_coins', color: color, balance: php(0)));
    expectRoundTrip(
      LiabilityAccount(
        id: loanId,
        name: 'Owed to Ana',
        icon: 'ic_coins',
        color: color,
        balance: php(-500000),
        dueDate: DateTime(2027, 2, 1),
      ),
    );
  });

  test('loan account round-trips, including semi-monthly days', () {
    final loan = LoanAccount(
      id: loanId,
      name: 'Car loan',
      icon: 'ic_bank',
      color: color,
      balance: php(-80000000),
      principalAmount: php(80000000),
      initialDate: DateTime(2026, 6, 1),
      annualContractualRate: Fixed.parse('8.5', decimalDigits: 1),
      loanTermInMonths: 36,
      paymentCycle: Frequency.semiMonthly,
      semiMonthlyDays: const SemiMonthlyDays(15, 30),
    );
    expectRoundTrip(loan);
    final row = viewRow(AccountModel.fromEntity(loan));
    expect(row['principal_amount'], 80000000);
    expect(row['payment_cycle'], 'semi_monthly');
    expect(row['first_day_of_semi_monthly'], 15);
  });

  test('rejects unknown types', () {
    expect(() => AccountModel.fromMap({'type': 'crypto'}), throwsArgumentError);
  });
}
