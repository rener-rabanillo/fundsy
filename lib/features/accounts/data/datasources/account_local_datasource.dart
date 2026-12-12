import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';
import 'package:fundsy/core/database/app_database.dart';
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/core/domain/id_generator.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/core/sync/sync_outbox.dart';
import 'package:fundsy/features/accounts/data/models/models.dart';

class AccountLocalDatasource {
  const AccountLocalDatasource(this._appDatabase, {this._outbox = const SyncOutbox()});

  final AppDatabase _appDatabase;
  final SyncOutbox _outbox;

  static const _detailTables = ['cash_accounts', 'credit_accounts', 'liability_accounts', 'loan_accounts'];

  SyncedTable get _transactions => SyncedTable('transactions', SyncEntityType.transaction, outbox: _outbox);
  SyncedTable get _reminders => SyncedTable('reminders', SyncEntityType.reminder, outbox: _outbox);

  Future<Database> get _database => _appDatabase.database;

  Future<List<AccountModel>> getAll() async {
    final database = await _database;
    final rows = await database.query('all_accounts', orderBy: 'is_closed ASC, name COLLATE NOCASE ASC');
    return rows.map(AccountModel.fromMap).toList(growable: false);
  }

  Future<AccountModel?> getById(Uint8List id) async {
    final database = await _database;
    final rows = await database.query('all_accounts', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : AccountModel.fromMap(rows.first);
  }

  /// Inserts the account and its details. A non-zero [openingBalance] (minor
  /// units, signed) becomes an `opening_balance` transaction at [openingAt]
  /// (local `YYYY-MM-DDTHH:MM:SS`).
  Future<void> insert(AccountModel model, {int openingBalance = 0, required String openingAt}) async {
    final database = await _database;

    await database.transaction((txn) async {
      await txn.insert('accounts', model.toAccountRow(), conflictAlgorithm: ConflictAlgorithm.abort);
      await txn.insert(model.detailTable, model.toDetailRow(), conflictAlgorithm: ConflictAlgorithm.abort);
      await _outbox.recordInsert(
        txn,
        SyncEntityType.account,
        model.id,
        await _payload(txn, model.id, model.detailTable),
      );

      if (openingBalance != 0) {
        await _transactions.insert(txn, {
          'id': DbCodecs.encodeId(IdGenerator.newId()),
          'account_id': model.id,
          'kind': 'opening_balance',
          'occurred_at': openingAt,
          'description': 'Starting balance',
          'debit': openingBalance < 0 ? -openingBalance : null,
          'credit': openingBalance > 0 ? openingBalance : null,
        });
      }
    });
  }

  /// Updates name, icon, color and details. Returns false when the account
  /// doesn't exist. Throws [RuleViolationException] when the type differs.
  Future<bool> update(AccountModel model) async {
    final database = await _database;

    return database.transaction((txn) async {
      final current = await _current(txn, model.id);
      if (current == null) return false;
      if (current.type != model.type) {
        throw const RuleViolationException('An account’s type can’t be changed.', code: AppErrorCode.accountTypeLocked);
      }

      final accountRow = model.toAccountRow()
        ..remove('id')
        ..remove('type')
        ..remove('is_closed');
      await txn.update(
        'accounts',
        {...accountRow, 'version': current.version + 1, 'updated_at': DbCodecs.utcNow()},
        where: 'id = ?',
        whereArgs: [model.id],
      );

      final detailRow = model.toDetailRow()
        ..remove('account_id')
        ..remove('account_type');
      if (detailRow.isNotEmpty) {
        await txn.update(model.detailTable, detailRow, where: 'account_id = ?', whereArgs: [model.id]);
      }

      await _outbox.recordUpdate(
        txn,
        SyncEntityType.account,
        model.id,
        await _payload(txn, model.id, model.detailTable),
        baseVersion: current.version,
      );
      return true;
    });
  }

  Future<bool> close(Uint8List id, int value) async {
    final database = await _database;

    return database.transaction((txn) async {
      final current = await _current(txn, id);
      if (current == null) return false;

      await txn.update(
        'accounts',
        {'is_closed': value, 'version': current.version + 1, 'updated_at': DbCodecs.utcNow()},
        where: 'id = ?',
        whereArgs: [id],
      );
      await _outbox.recordUpdate(
        txn,
        SyncEntityType.account,
        id,
        await _payload(txn, id, _detailTableFor(current.type)),
        baseVersion: current.version,
      );
      return true;
    });
  }

  /// Hard delete, together with its opening balance transaction. Blocked by
  /// any other transaction or by scheduled transactions.
  Future<bool> delete(Uint8List id) async {
    final database = await _database;

    return database.transaction((txn) async {
      final current = await _current(txn, id);
      if (current == null) return false;

      final transactionCount = Sqflite.firstIntValue(
        await txn.rawQuery("SELECT COUNT(*) FROM transactions WHERE account_id = ? AND kind <> 'opening_balance';", [
          id,
        ]),
      )!;
      if (transactionCount > 0) {
        throw DependencyException(
          'Account is used in $transactionCount transaction record${transactionCount > 1 ? 's' : ''}.',
          code: AppErrorCode.accountHasTransactions,
          args: {'count': transactionCount},
        );
      }

      final scheduleCount = Sqflite.firstIntValue(
        await txn.rawQuery(
          'SELECT COUNT(*) FROM scheduled_transactions WHERE source_account_id = ? OR destination_account_id = ?;',
          [id, id],
        ),
      )!;
      if (scheduleCount > 0) {
        throw DependencyException(
          'Account is used in $scheduleCount scheduled transaction${scheduleCount > 1 ? 's' : ''}.',
          code: AppErrorCode.accountHasSchedules,
          args: {'count': scheduleCount},
        );
      }

      final openingBalances = await txn.query(
        'transactions',
        columns: ['id'],
        where: "account_id = ? AND kind = 'opening_balance'",
        whereArgs: [id],
      );
      for (final row in openingBalances) {
        await _transactions.delete(txn, row['id'] as Uint8List);
      }

      // Its reminder goes too, through the outbox (the cleanup trigger alone
      // wouldn't be synced).
      final reminders = await txn.query('reminders', columns: ['id'], where: 'entity_id = ?', whereArgs: [id]);
      for (final row in reminders) {
        await _reminders.delete(txn, row['id'] as Uint8List);
      }

      await txn.delete('accounts', where: 'id = ?', whereArgs: [id]);
      await _outbox.recordDelete(txn, SyncEntityType.account, id, baseVersion: current.version);
      return true;
    });
  }

  Future<({String type, int version})?> _current(DatabaseExecutor db, Uint8List id) async {
    final rows = await db.query('accounts', columns: ['type', 'version'], where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return (type: rows.first['type'] as String, version: rows.first['version'] as int);
  }

  /// Sync payload: the `accounts` row merged with its detail row.
  Future<Map<String, Object?>> _payload(DatabaseExecutor db, Uint8List id, String detailTable) async {
    final account = await db.query('accounts', where: 'id = ?', whereArgs: [id]);
    final detail = await db.query(detailTable, where: 'account_id = ?', whereArgs: [id]);
    return {
      ...account.first,
      for (final entry in detail.first.entries)
        if (entry.key != 'account_id' && entry.key != 'account_type') entry.key: entry.value,
    };
  }

  static String _detailTableFor(String type) => switch (type) {
    'cash' || 'asset' => _detailTables[0],
    'credit' => _detailTables[1],
    'liability' => _detailTables[2],
    'loan' => _detailTables[3],
    _ => throw ArgumentError.value(type, 'type', 'Unknown account type'),
  };
}
