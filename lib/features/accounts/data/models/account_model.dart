import 'dart:typed_data';

import 'package:money2/money2.dart';

import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';

part 'cash_account_model.dart';
part 'credit_account_model.dart';
part 'liability_account_model.dart';
part 'loan_account_model.dart';

/// Row shape of an account: the `accounts` row plus one subtype row.
/// [fromMap] reads a row of the `all_accounts` view.
sealed class AccountModel {
  AccountModel._fromRow(Map<String, Object?> row)
    : id = row['id'] as Uint8List,
      type = row['type'] as String,
      name = row['name'] as String,
      icon = row['icon'] as String,
      color = row['color'] as int,
      isClosed = row['is_closed'] as int,
      balance = (row['balance'] as int?) ?? 0;

  AccountModel._fromEntity(Account account)
    : id = DbCodecs.encodeId(account.id),
      type = account.type.name,
      name = account.name,
      icon = account.icon,
      color = DbCodecs.encodeColor(account.color),
      isClosed = DbCodecs.encodeBool(account.isClosed),
      balance = DbCodecs.encodeMoney(account.balance);

  factory AccountModel.fromMap(Map<String, Object?> row) {
    final type = row['type'] as String;
    return switch (type) {
      'cash' || 'asset' => CashAccountModel.fromMap(row),
      'credit' => CreditAccountModel.fromMap(row),
      'liability' => LiabilityAccountModel.fromMap(row),
      'loan' => LoanAccountModel.fromMap(row),
      _ => throw ArgumentError.value(type, 'type', 'Unknown account type'),
    };
  }

  factory AccountModel.fromEntity(Account account) => switch (account) {
    CashAccount() => CashAccountModel.fromEntity(account),
    CreditAccount() => CreditAccountModel.fromEntity(account),
    LiabilityAccount() => LiabilityAccountModel.fromEntity(account),
    LoanAccount() => LoanAccountModel.fromEntity(account),
  };

  final Uint8List id;
  final String type;
  final String name;
  final String icon;
  final int color;
  final int isClosed;

  /// Derived (read from the view). Never written.
  final int balance;

  /// The subtype table that holds this account's details.
  String get detailTable;

  /// Columns of the `accounts` table.
  Map<String, Object?> toAccountRow() => {
    'id': id,
    'type': type,
    'name': name,
    'icon': icon,
    'color': color,
    'is_closed': isClosed,
  };

  /// Columns of [detailTable], including `account_id` and `account_type`.
  Map<String, Object?> toDetailRow();

  /// [currency] is the app-wide currency setting (see CurrencySettings).
  Account toEntity(Currency currency);

  Map<String, Object?> get _detailKeys => {'account_id': id, 'account_type': type};
}
