part of 'account_model.dart';

final class LiabilityAccountModel extends AccountModel {
  LiabilityAccountModel.fromMap(super.row) : dueDate = row['due_date'] as String?, super._fromRow();

  LiabilityAccountModel.fromEntity(LiabilityAccount super.account)
    : dueDate = DbCodecs.encodeDateOrNull(account.dueDate),
      super._fromEntity();

  final String? dueDate;

  @override
  String get detailTable => 'liability_accounts';

  @override
  Map<String, Object?> toDetailRow() => {..._detailKeys, 'due_date': dueDate};

  @override
  LiabilityAccount toEntity(Currency currency) => LiabilityAccount(
    id: DbCodecs.decodeId(id),
    name: name,
    icon: icon,
    color: DbCodecs.decodeColor(color),
    balance: DbCodecs.decodeMoney(balance, currency),
    isClosed: DbCodecs.decodeBool(isClosed),
    dueDate: DbCodecs.decodeDateOrNull(dueDate),
  );
}
