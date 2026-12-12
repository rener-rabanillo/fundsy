import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/recurrence.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';

/// A change to an account's balance: positive for money in, negative for
/// money out. Built from the account's transactions (`signedAmount`).
final class BalanceChange {
  const BalanceChange(this.at, this.amount);

  final DateTime at;
  final Money amount;
}

/// The interest earned over one payout period, `[periodStart, periodEnd)`.
/// It is paid at the first instant of [periodEnd].
final class InterestPayout {
  const InterestPayout({
    required this.periodStart,
    required this.periodEnd,
    required this.gross,
    required this.withholdingTax,
  });

  final DateTime periodStart;
  final DateTime periodEnd;
  final Money gross;
  final Money withholdingTax;

  Money get net => gross - withholdingTax;

  /// When the payout is credited: midnight at the start of [periodEnd].
  DateTime get payoutAt => periodEnd;
}

/// Computes earned interest with daily accrual, compounded on every payout.
///
/// - Payout periods are counted from [EarnedInterest.startDate] in steps of
///   the payout cycle (see [Recurrence.stepFromStart]); a monthly cycle that
///   starts on the 31st pays on the last day of shorter months.
/// - Each day accrues `end-of-day balance × annual rate ÷ days in the year`,
///   where the year has 360 days (Actual/360), 365 (Actual/365) or the real
///   365/366 of that day's year (Actual/Actual). A day earns nothing when its
///   balance is below the required daily balance or not positive.
/// - Accrual is kept at 12 decimal places and rounded to the currency only
///   once per period. Withholding tax is that percentage of the rounded gross
///   interest, rounded half away from zero.
/// - Each payout is credited at the start of its period end, so it is part of
///   the balance from then on: interest compounds once per payout cycle.
abstract final class EarnedInterestCalculator {
  static const int _scale = 12;
  static final Fixed _hundred = Fixed.fromInt(100, decimalDigits: 0);

  /// The end date of payout period [index] (1-based): the date the period's
  /// interest is paid.
  static DateTime periodEnd(EarnedInterest interest, int index) => _recurrence(interest).stepFromStart(index);

  /// The payouts of every period that ends after [paidThrough] (the end of the
  /// last period already paid, or null when none was) and on or before
  /// [until]. Payouts of zero are included.
  ///
  /// [changes] must include the interest already paid, so it compounds.
  static List<InterestPayout> payoutsThrough(
    EarnedInterest interest,
    List<BalanceChange> changes, {
    required Currency currency,
    DateTime? paidThrough,
    required DateTime until,
  }) {
    final firstIndex = _firstUnpaidIndex(interest, paidThrough);
    final ends = <DateTime>[];
    for (var index = firstIndex; ; index++) {
      final end = periodEnd(interest, index);
      if (end.isAfter(until)) break;
      ends.add(end);
    }
    if (ends.isEmpty) return const [];
    return _simulate(interest, changes, currency, periodEnd(interest, firstIndex - 1), ends);
  }

  /// The next payout after [now], estimated from the balance as it stands
  /// (earlier unpaid periods are included and compounded first). Null when
  /// interest hasn't started accruing in time for a period ending after now.
  static InterestPayout? nextPayout(
    EarnedInterest interest,
    List<BalanceChange> changes, {
    required Currency currency,
    DateTime? paidThrough,
    required DateTime now,
  }) {
    var index = _firstUnpaidIndex(interest, paidThrough);
    var end = periodEnd(interest, index);
    while (!end.isAfter(now)) {
      end = periodEnd(interest, ++index);
    }
    final payouts = payoutsThrough(interest, changes, currency: currency, paidThrough: paidThrough, until: end);
    return payouts.isEmpty ? null : payouts.last;
  }

  /// The first period index whose end is after [paidThrough].
  static int _firstUnpaidIndex(EarnedInterest interest, DateTime? paidThrough) {
    var index = 1;
    if (paidThrough == null) return index;
    final paidDay = _dateOf(paidThrough);
    while (!periodEnd(interest, index).isAfter(paidDay)) {
      index++;
    }
    return index;
  }

  static List<InterestPayout> _simulate(
    EarnedInterest interest,
    List<BalanceChange> changes,
    Currency currency,
    DateTime firstStart,
    List<DateTime> ends,
  ) {
    final sorted = [...changes]..sort((a, b) => a.at.compareTo(b.at));
    final zero = Fixed.fromInt(0, decimalDigits: _scale);
    final required = interest.requiredDailyBalance.amount;
    final rate = interest.annualInterestRate;

    var balance = Fixed.fromInt(0, decimalDigits: currency.decimalDigits);
    var next = 0;
    void applyBefore(DateTime moment) {
      while (next < sorted.length && sorted[next].at.isBefore(moment)) {
        balance += sorted[next].amount.amount;
        next++;
      }
    }

    applyBefore(firstStart);
    final payouts = <InterestPayout>[];
    var periodStart = firstStart;
    for (final end in ends) {
      var accrued = zero;
      for (var day = periodStart; day.isBefore(end); day = DateTime(day.year, day.month, day.day + 1)) {
        applyBefore(DateTime(day.year, day.month, day.day + 1));
        if (balance <= Fixed.zero || balance < required) continue;
        final daily =
            (balance.copyWith(decimalDigits: _scale) * rate).copyWith(decimalDigits: _scale) /
            Fixed.fromInt(100 * _daysInYear(interest.dayCountConvention, day), decimalDigits: 0);
        accrued += daily;
      }

      final gross = Money.fromFixedWithCurrency(accrued, currency);
      final tax = Money.fromFixedWithCurrency(
        (gross.amount.copyWith(decimalDigits: _scale) * interest.withholdingTax).copyWith(decimalDigits: _scale) /
            _hundred,
        currency,
      );
      final payout = InterestPayout(periodStart: periodStart, periodEnd: end, gross: gross, withholdingTax: tax);
      payouts.add(payout);
      // Paid at the start of `end`: it earns interest from that day on.
      balance += payout.net.amount;
      periodStart = end;
    }
    return payouts;
  }

  static int _daysInYear(DayCountConvention convention, DateTime day) => switch (convention) {
    DayCountConvention.actual360 => 360,
    DayCountConvention.actual365 => 365,
    DayCountConvention.actualActual => DateTime.utc(day.year + 1).difference(DateTime.utc(day.year)).inDays,
  };

  static Recurrence _recurrence(EarnedInterest interest) =>
      Recurrence(start: _dateOf(interest.startDate), cycle: interest.payoutCycle);

  static DateTime _dateOf(DateTime value) => DateTime(value.year, value.month, value.day);
}
