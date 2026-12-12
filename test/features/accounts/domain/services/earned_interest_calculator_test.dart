import 'package:flutter_test/flutter_test.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/accounts/domain/services/earned_interest_calculator.dart';

import '../../../../helpers/fixtures.dart';

EarnedInterest _interest({
  String rate = '3.65',
  String tax = '20',
  int required = 0,
  DayCountConvention convention = DayCountConvention.actual365,
  Frequency cycle = Frequency.monthly,
  DateTime? start,
}) => EarnedInterest(
  annualInterestRate: Fixed.parse(rate),
  withholdingTax: Fixed.parse(tax),
  requiredDailyBalance: php(required),
  dayCountConvention: convention,
  payoutCycle: cycle,
  startDate: start ?? DateTime(2026, 12, 1),
  categoryId: salaryId,
);

void main() {
  // ₱100,000.00 deposited when interest starts.
  final deposit = [BalanceChange(DateTime(2026, 12, 1), php(10000000))];

  List<InterestPayout> payouts(
    EarnedInterest interest,
    List<BalanceChange> changes,
    DateTime until, {
    DateTime? paid,
  }) => EarnedInterestCalculator.payoutsThrough(interest, changes, currency: currency, paidThrough: paid, until: until);

  test('accrues daily and compounds once per payout', () {
    final result = payouts(_interest(), deposit, DateTime(2027, 2, 1));
    expect(result, hasLength(2));

    // December: ₱100,000 × 3.65% ÷ 365 = ₱10.00 a day × 31 days.
    expect(result[0].periodStart, DateTime(2026, 12, 1));
    expect(result[0].periodEnd, DateTime(2027, 1, 1));
    expect(result[0].gross, php(31000));
    expect(result[0].withholdingTax, php(6200));
    expect(result[0].net, php(24800));

    // January earns on ₱100,248.00: ₱10.0248 × 31 = ₱310.7688 → ₱310.77; 20% tax = ₱62.154 → ₱62.15.
    expect(result[1].periodEnd, DateTime(2027, 2, 1));
    expect(result[1].gross, php(31077));
    expect(result[1].withholdingTax, php(6215));
    expect(result[1].net, php(24862));
  });

  test('only unpaid periods are returned, compounding on interest already paid', () {
    final paid = [...deposit, BalanceChange(DateTime(2027, 1, 1), php(24800))];
    final result = payouts(_interest(), paid, DateTime(2027, 2, 1), paid: DateTime(2027, 1, 1));
    expect(result.single.periodStart, DateTime(2027, 1, 1));
    expect(result.single.gross, php(31077));
  });

  test('no period has ended yet', () {
    expect(payouts(_interest(), deposit, DateTime(2026, 12, 31, 23, 59)), isEmpty);
  });

  test('days below the required daily balance earn nothing', () {
    final changes = [...deposit, BalanceChange(DateTime(2026, 12, 16, 12), php(-6000000))];
    // 15 days on ₱100,000 earn ₱150.00; the remaining 16 days on ₱40,000 are below ₱50,000.
    final result = payouts(_interest(required: 5000000), changes, DateTime(2027, 1, 1));
    expect(result.single.gross, php(15000));
  });

  test('a balance that is zero or negative earns nothing', () {
    final result = payouts(_interest(), [BalanceChange(DateTime(2026, 11, 1), php(-500))], DateTime(2027, 1, 1));
    expect(result.single.gross, php(0));
  });

  test('day-count conventions', () {
    // 3.6% on ₱100,000 for December over 360 days: ₱10.00 a day.
    expect(
      payouts(
        _interest(rate: '3.6', convention: DayCountConvention.actual360),
        deposit,
        DateTime(2027, 1, 1),
      ).single.gross,
      php(31000),
    );

    // Actual/Actual in a leap year: 3.66% ÷ 366 = ₱10.00 a day for February 2028.
    final leap = _interest(rate: '3.66', convention: DayCountConvention.actualActual, start: DateTime(2028, 2, 1));
    expect(
      payouts(leap, [BalanceChange(DateTime(2028, 2, 1), php(10000000))], DateTime(2028, 3, 1)).single.gross,
      php(29000),
    );
  });

  test('period ends follow the payout cycle and clamp to month ends', () {
    final endOfMonth = _interest(start: DateTime(2027, 1, 31));
    expect(EarnedInterestCalculator.periodEnd(endOfMonth, 1), DateTime(2027, 2, 28));
    expect(EarnedInterestCalculator.periodEnd(endOfMonth, 2), DateTime(2027, 3, 31));
    expect(EarnedInterestCalculator.periodEnd(_interest(cycle: Frequency.quarterly), 1), DateTime(2027, 3, 1));
  });

  test('nextPayout estimates the period after now', () {
    final next = EarnedInterestCalculator.nextPayout(
      _interest(),
      deposit,
      currency: currency,
      now: DateTime(2027, 1, 10),
    );
    expect(next!.periodEnd, DateTime(2027, 2, 1));
    expect(next.gross, php(31077));
  });
}
