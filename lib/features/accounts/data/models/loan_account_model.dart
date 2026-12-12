part of 'account_model.dart';

final class LoanAccountModel extends AccountModel {
  LoanAccountModel.fromMap(super.row)
    : principalAmount = row['principal_amount'] as int,
      initialDate = row['initial_date'] as String,
      annualContractualRate = (row['annual_contractual_rate'] as num).toDouble(),
      loanTermInMonths = row['loan_term_in_months'] as int,
      paymentCycle = row['payment_cycle'] as String,
      firstDayOfSemiMonthly = row['first_day_of_semi_monthly'] as int?,
      secondDayOfSemiMonthly = row['second_day_of_semi_monthly'] as int?,
      super._fromRow();

  LoanAccountModel.fromEntity(LoanAccount super.account)
    : principalAmount = DbCodecs.encodeMoney(account.principalAmount),
      initialDate = DbCodecs.encodeDate(account.initialDate),
      annualContractualRate = DbCodecs.encodeRate(account.annualContractualRate),
      loanTermInMonths = account.loanTermInMonths,
      paymentCycle = DbCodecs.encodeFrequency(account.paymentCycle),
      firstDayOfSemiMonthly = account.semiMonthlyDays?.first,
      secondDayOfSemiMonthly = account.semiMonthlyDays?.second,
      super._fromEntity();

  final int principalAmount;
  final String initialDate;
  final double annualContractualRate;
  final int loanTermInMonths;
  final String paymentCycle;
  final int? firstDayOfSemiMonthly;
  final int? secondDayOfSemiMonthly;

  @override
  String get detailTable => 'loan_accounts';

  @override
  Map<String, Object?> toDetailRow() => {
    ..._detailKeys,
    'principal_amount': principalAmount,
    'initial_date': initialDate,
    'annual_contractual_rate': annualContractualRate,
    'loan_term_in_months': loanTermInMonths,
    'payment_cycle': paymentCycle,
    'first_day_of_semi_monthly': firstDayOfSemiMonthly,
    'second_day_of_semi_monthly': secondDayOfSemiMonthly,
  };

  @override
  LoanAccount toEntity(Currency currency) => LoanAccount(
    id: DbCodecs.decodeId(id),
    name: name,
    icon: icon,
    color: DbCodecs.decodeColor(color),
    balance: DbCodecs.decodeMoney(balance, currency),
    isClosed: DbCodecs.decodeBool(isClosed),
    principalAmount: DbCodecs.decodeMoney(principalAmount, currency),
    initialDate: DbCodecs.decodeDate(initialDate),
    annualContractualRate: DbCodecs.decodeRate(annualContractualRate),
    loanTermInMonths: loanTermInMonths,
    paymentCycle: DbCodecs.decodeFrequency(paymentCycle),
    semiMonthlyDays: firstDayOfSemiMonthly != null && secondDayOfSemiMonthly != null
        ? SemiMonthlyDays(firstDayOfSemiMonthly!, secondDayOfSemiMonthly!)
        : null,
  );
}
