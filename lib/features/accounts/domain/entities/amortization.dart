import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/core/domain/payment_schedule.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';

/// One scheduled payment of a loan.
final class AmortizationPayment {
  const AmortizationPayment({
    required this.number,
    required this.dueDate,
    required this.amount,
    required this.interest,
    required this.principal,
    required this.balanceAfter,
    required this.amountPaid,
  });

  /// 1-based position in the schedule.
  final int number;
  final DateTime dueDate;

  /// The amount due for this period ([interest] + [principal]).
  final Money amount;
  final Money interest;
  final Money principal;

  /// The principal still owed after this payment.
  final Money balanceAfter;

  /// How much of [amount] is covered by payments so far. Payments fill the
  /// schedule in order: a period is only credited once every earlier period
  /// is fully paid.
  final Money amountPaid;

  bool get isPaid => amountPaid >= amount;

  /// 0–1, for progress bars.
  double get progress => amount.isZero ? 1.0 : (amountPaid.dividedBy(amount)).clamp(0.0, 1.0);
}

/// The payment schedule of a [LoanAccount], computed with the standard
/// amortization formula `A = P·r / (1 − (1 + r)^−n)`, where `r` is the
/// contractual rate per payment period and `n` the number of payments.
/// Each period's interest is rounded to minor units, and the last payment
/// absorbs the rounding so the balance ends at exactly zero.
final class AmortizationSchedule {
  const AmortizationSchedule({required this.payments, required this.totalPaid});

  final List<AmortizationPayment> payments;

  /// Sum of the payments made toward the loan.
  final Money totalPaid;

  /// Precision used for rates and the compound factor.
  static const int _scale = 18;

  /// Builds the schedule for [loan], marking [totalPaid] against the periods
  /// in order.
  factory AmortizationSchedule.forLoan(LoanAccount loan, {Money? totalPaid}) {
    final principal = loan.principalAmount;
    final currency = principal.currency;
    final paid = totalPaid ?? Money.fromIntWithCurrency(0, currency);
    final count = paymentCount(loan.paymentCycle, loan.loanTermInMonths);
    final dates = dueDates(loan, count);
    final rate = periodicRate(loan.annualContractualRate, loan.paymentCycle);
    final regular = regularPayment(principal, rate, count);

    final payments = <AmortizationPayment>[];
    var balance = principal;
    var unallocated = paid;
    for (var number = 1; number <= count; number++) {
      final interest = balance.multiplyByFixed(rate);
      final amount = number == count ? balance + interest : regular;
      final principalPart = amount - interest;
      balance -= principalPart;

      final covered = unallocated.isNegative
          ? Money.fromIntWithCurrency(0, currency)
          : (unallocated > amount ? amount : unallocated);
      unallocated -= covered;

      payments.add(
        AmortizationPayment(
          number: number,
          dueDate: dates[number - 1],
          amount: amount,
          interest: interest,
          principal: principalPart,
          balanceAfter: balance,
          amountPaid: covered,
        ),
      );
    }
    return AmortizationSchedule(payments: List.unmodifiable(payments), totalPaid: paid);
  }

  /// Payments per year for each loan payment cycle.
  static int paymentsPerYear(Frequency cycle) => PaymentSchedule.periodsPerYear(cycle);

  /// The number of payments over [termInMonths], rounded to the nearest whole
  /// payment for weekly and bi-weekly cycles.
  static int paymentCount(Frequency cycle, int termInMonths) => PaymentSchedule.periodCount(cycle, termInMonths);

  /// The annual percentage rate divided over the payment periods, as a
  /// fraction (12% monthly → 0.01).
  static Fixed periodicRate(Fixed annualPercent, Frequency cycle) {
    final scaled = annualPercent.copyWith(decimalDigits: _scale);
    final divisor = Fixed.fromInt(100 * paymentsPerYear(cycle), decimalDigits: 0).copyWith(decimalDigits: _scale);
    return scaled / divisor;
  }

  /// The level payment, rounded to minor units.
  static Money regularPayment(Money principal, Fixed rate, int count) {
    if (rate == Fixed.zero) return principal.divideByFixed(Fixed.fromInt(count, decimalDigits: 0));
    final one = Fixed.one.copyWith(decimalDigits: _scale);
    final growth = (one + rate).copyWith(decimalDigits: _scale).pow(count);
    final factor = ((rate * growth).copyWith(decimalDigits: _scale) / (growth - one)).copyWith(decimalDigits: _scale);
    return principal.multiplyByFixed(factor);
  }

  /// The [count] due dates after the loan's initial date (see
  /// [PaymentSchedule.dueDates]).
  static List<DateTime> dueDates(LoanAccount loan, int count) => PaymentSchedule.dueDates(
    initialDate: loan.initialDate,
    cycle: loan.paymentCycle,
    count: count,
    semiMonthlyDays: loan.semiMonthlyDays,
  );
}
