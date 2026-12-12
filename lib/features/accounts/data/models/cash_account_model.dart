part of 'account_model.dart';

final class CashAccountModel extends AccountModel {
  CashAccountModel.fromMap(super.row)
    : earnedInterestEnabled = row['earned_interest_enabled'] as int,
      annualInterestRate = (row['annual_interest_rate'] as num?)?.toDouble(),
      withholdingTax = (row['withholding_tax'] as num?)?.toDouble(),
      requiredDailyBalance = row['required_daily_balance'] as int?,
      dayCountConvention = row['day_count_convention'] as String?,
      payoutCycle = row['payout_cycle'] as String?,
      interestStartDate = row['interest_start_date'] as String?,
      interestCategoryId = row['interest_category_id'] as Uint8List?,
      super._fromRow();

  CashAccountModel.fromEntity(CashAccount super.account)
    : earnedInterestEnabled = DbCodecs.encodeBool(account.earnedInterestEnabled),
      annualInterestRate = DbCodecs.encodeRateOrNull(account.earnedInterest?.annualInterestRate),
      withholdingTax = DbCodecs.encodeRateOrNull(account.earnedInterest?.withholdingTax),
      requiredDailyBalance = DbCodecs.encodeMoneyOrNull(account.earnedInterest?.requiredDailyBalance),
      dayCountConvention = account.earnedInterest?.dayCountConvention.dbValue,
      payoutCycle = DbCodecs.encodeFrequencyOrNull(account.earnedInterest?.payoutCycle),
      interestStartDate = DbCodecs.encodeDateOrNull(account.earnedInterest?.startDate),
      interestCategoryId = DbCodecs.encodeIdOrNull(account.earnedInterest?.categoryId),
      super._fromEntity();

  final int earnedInterestEnabled;
  final double? annualInterestRate;
  final double? withholdingTax;
  final int? requiredDailyBalance;
  final String? dayCountConvention;
  final String? payoutCycle;
  final String? interestStartDate;
  final Uint8List? interestCategoryId;

  @override
  String get detailTable => 'cash_accounts';

  @override
  Map<String, Object?> toDetailRow() => {
    ..._detailKeys,
    'earned_interest_enabled': earnedInterestEnabled,
    'annual_interest_rate': annualInterestRate,
    'withholding_tax': withholdingTax,
    'required_daily_balance': requiredDailyBalance,
    'day_count_convention': dayCountConvention,
    'payout_cycle': payoutCycle,
    'interest_start_date': interestStartDate,
    'interest_category_id': interestCategoryId,
  };

  @override
  CashAccount toEntity(Currency currency) => CashAccount(
    id: DbCodecs.decodeId(id),
    type: AccountType.values.byName(type),
    name: name,
    icon: icon,
    color: DbCodecs.decodeColor(color),
    balance: DbCodecs.decodeMoney(balance, currency),
    isClosed: DbCodecs.decodeBool(isClosed),
    // The details are kept while automatic posting is off.
    earnedInterest: annualInterestRate != null
        ? EarnedInterest(
            annualInterestRate: DbCodecs.decodeRate(annualInterestRate),
            withholdingTax: DbCodecs.decodeRate(withholdingTax),
            requiredDailyBalance: DbCodecs.decodeMoney(requiredDailyBalance, currency),
            dayCountConvention: DayCountConvention.fromDb(dayCountConvention!),
            payoutCycle: DbCodecs.decodeFrequency(payoutCycle),
            startDate: DbCodecs.decodeDate(interestStartDate),
            categoryId: DbCodecs.decodeId(interestCategoryId),
            isEnabled: DbCodecs.decodeBool(earnedInterestEnabled),
          )
        : null,
  );
}
