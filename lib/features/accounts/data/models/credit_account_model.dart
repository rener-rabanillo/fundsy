part of 'account_model.dart';

final class CreditAccountModel extends AccountModel {
  CreditAccountModel.fromMap(super.row)
    : creditLimit = row['credit_limit'] as int,
      statementDay = row['statement_day'] as int,
      paymentGracePeriod = row['payment_grace_period'] as int,
      super._fromRow();

  CreditAccountModel.fromEntity(CreditAccount super.account)
    : creditLimit = DbCodecs.encodeMoney(account.creditLimit),
      statementDay = account.statementDay,
      paymentGracePeriod = account.paymentGracePeriod,
      super._fromEntity();

  final int creditLimit;
  final int statementDay;
  final int paymentGracePeriod;

  @override
  String get detailTable => 'credit_accounts';

  @override
  Map<String, Object?> toDetailRow() => {
    ..._detailKeys,
    'credit_limit': creditLimit,
    'statement_day': statementDay,
    'payment_grace_period': paymentGracePeriod,
  };

  @override
  CreditAccount toEntity(Currency currency) => CreditAccount(
    id: DbCodecs.decodeId(id),
    name: name,
    icon: icon,
    color: DbCodecs.decodeColor(color),
    balance: DbCodecs.decodeMoney(balance, currency),
    isClosed: DbCodecs.decodeBool(isClosed),
    creditLimit: DbCodecs.decodeMoney(creditLimit, currency),
    statementDay: statementDay,
    paymentGracePeriod: paymentGracePeriod,
  );
}
