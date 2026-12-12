import 'package:flutter_test/flutter_test.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/features/accounts/domain/entities/amortization.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';

import '../../../../helpers/fixtures.dart';

LoanAccount loan({
  int principal = 1200000,
  String rate = '12',
  int term = 12,
  Frequency cycle = Frequency.monthly,
  SemiMonthlyDays? days,
  DateTime? initialDate,
}) => LoanAccount(
  id: loanId,
  name: 'Loan',
  icon: 'ic_bank',
  color: color,
  balance: php(0),
  principalAmount: php(principal),
  initialDate: initialDate ?? DateTime(2026, 1, 10),
  annualContractualRate: Fixed.parse(rate),
  loanTermInMonths: term,
  paymentCycle: cycle,
  semiMonthlyDays: days,
);

void main() {
  group('payments', () {
    // Expected values checked independently with Python's decimal module
    // (half-up rounding to centavos per period).
    final cases = [
      (
        name: '₱12,000 at 12% for 12 months, monthly',
        loan: loan(),
        count: 12,
        regular: php(106619),
        firstInterest: php(12000),
        last: php(106614),
        lastInterest: php(1056),
      ),
      (
        name: '₱100,000 at 6% for 12 months, semi-monthly',
        loan: loan(principal: 10000000, rate: '6', cycle: Frequency.semiMonthly, days: const SemiMonthlyDays(15, 31)),
        count: 24,
        regular: php(429812),
        firstInterest: php(25000),
        last: php(429813),
        lastInterest: php(1072),
      ),
      (
        name: '₱12,000 at 0% for 12 months, monthly',
        loan: loan(rate: '0'),
        count: 12,
        regular: php(100000),
        firstInterest: php(0),
        last: php(100000),
        lastInterest: php(0),
      ),
    ];

    for (final c in cases) {
      test(c.name, () {
        final schedule = AmortizationSchedule.forLoan(c.loan);
        final payments = schedule.payments;

        expect(payments, hasLength(c.count));
        expect(payments.first.amount, c.regular);
        expect(payments.first.interest, c.firstInterest);
        expect(payments.last.amount, c.last);
        expect(payments.last.interest, c.lastInterest);
        expect(payments.last.balanceAfter, php(0));

        final principalPaid = payments.fold(php(0), (sum, payment) => sum + payment.principal);
        expect(principalPaid, c.loan.principalAmount);
      });
    }
  });

  group('payment count', () {
    test('rounds weekly and bi-weekly payments to the nearest whole payment', () {
      expect(AmortizationSchedule.paymentCount(Frequency.weekly, 12), 52);
      expect(AmortizationSchedule.paymentCount(Frequency.biWeekly, 12), 26);
      expect(AmortizationSchedule.paymentCount(Frequency.weekly, 1), 4);
      expect(AmortizationSchedule.paymentCount(Frequency.semiMonthly, 6), 12);
      expect(AmortizationSchedule.paymentCount(Frequency.monthly, 36), 36);
    });
  });

  group('due dates', () {
    test('monthly payments clamp to the last day of short months', () {
      final dates = AmortizationSchedule.dueDates(loan(initialDate: DateTime(2026, 1, 31)), 3);
      expect(dates, [DateTime(2026, 2, 28), DateTime(2026, 3, 31), DateTime(2026, 4, 30)]);
    });

    test('semi-monthly payments start with the first day after the initial date', () {
      final dates = AmortizationSchedule.dueDates(
        loan(cycle: Frequency.semiMonthly, days: const SemiMonthlyDays(15, 31), initialDate: DateTime(2026, 1, 15)),
        4,
      );
      expect(dates, [DateTime(2026, 1, 31), DateTime(2026, 2, 15), DateTime(2026, 2, 28), DateTime(2026, 3, 15)]);
    });

    test('weekly and bi-weekly payments fall every 7 or 14 days', () {
      expect(AmortizationSchedule.dueDates(loan(cycle: Frequency.weekly, initialDate: DateTime(2026, 12, 25)), 2), [
        DateTime(2027, 1, 1),
        DateTime(2027, 1, 8),
      ]);
      expect(AmortizationSchedule.dueDates(loan(cycle: Frequency.biWeekly), 2), [
        DateTime(2026, 1, 24),
        DateTime(2026, 2, 7),
      ]);
    });
  });

  group('progress', () {
    test('payments fill the periods in order', () {
      final schedule = AmortizationSchedule.forLoan(loan(rate: '0'), totalPaid: php(150000));
      final payments = schedule.payments;

      expect(payments[0].amountPaid, php(100000));
      expect(payments[0].isPaid, isTrue);
      expect(payments[1].amountPaid, php(50000));
      expect(payments[1].isPaid, isFalse);
      expect(payments[1].progress, 0.5);
      expect(payments[2].amountPaid, php(0));
    });

    test('no payments leaves every period unpaid', () {
      final payments = AmortizationSchedule.forLoan(loan()).payments;
      expect(payments.every((payment) => !payment.isPaid && payment.amountPaid.isZero), isTrue);
    });
  });
}
