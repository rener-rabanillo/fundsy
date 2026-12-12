import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';
import 'package:fundsy/core/database/app_database.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/core/sync/sync_outbox.dart';
import 'package:fundsy/features/transactions/data/models/transaction_model.dart';
import 'package:fundsy/features/transactions/data/models/transfer_model.dart';

class TransactionLocalDatasource {
  TransactionLocalDatasource(this._appDatabase, {SyncOutbox outbox = const SyncOutbox()})
    : _transactions = SyncedTable('transactions', SyncEntityType.transaction, outbox: outbox),
      _transfers = SyncedTable('transfers', SyncEntityType.transfer, outbox: outbox);

  final AppDatabase _appDatabase;
  final SyncedTable _transactions;
  final SyncedTable _transfers;

  static const String _transferSelect = '''
    SELECT
      tr.id, tr.source_transaction_id, tr.destination_transaction_id,
      s.account_id AS source_account_id, d.account_id AS destination_account_id,
      s.debit AS amount, s.occurred_at, s.description, s.note,
      COALESCE(s.category_id, d.category_id) AS category_id
    FROM transfers tr
    JOIN transactions s ON s.id = tr.source_transaction_id
    JOIN transactions d ON d.id = tr.destination_transaction_id
  ''';

  Future<Database> get _database => _appDatabase.database;

  /// [from] (inclusive) and [to] (exclusive) are local `YYYY-MM-DDTHH:MM:SS`.
  Future<List<TransactionModel>> getAll({Uint8List? accountId, Uint8List? categoryId, String? from, String? to}) async {
    final database = await _database;
    final where = <String>[];
    final args = <Object>[];
    if (accountId != null) {
      where.add('account_id = ?');
      args.add(accountId);
    }
    if (categoryId != null) {
      where.add('category_id = ?');
      args.add(categoryId);
    }
    if (from != null) {
      where.add('occurred_at >= ?');
      args.add(from);
    }
    if (to != null) {
      where.add('occurred_at < ?');
      args.add(to);
    }

    final rows = await database.query(
      'transactions',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'occurred_at DESC, id DESC',
    );
    return rows.map(TransactionModel.fromMap).toList(growable: false);
  }

  Future<TransactionModel?> getById(Uint8List id) async {
    final database = await _database;
    final rows = await database.query('transactions', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : TransactionModel.fromMap(rows.first);
  }

  Future<void> insert(TransactionModel model) async {
    final database = await _database;
    await database.transaction((txn) => _transactions.insert(txn, model.toMap()));
  }

  /// Inserts every row (each with its outbox entry) in one SQLite
  /// transaction, so a failure saves nothing. Throws [RuleViolationException]
  /// when a row's `import_fingerprint` is already stored (checked inside the
  /// transaction, so the outbox never records a rejected row).
  Future<void> insertAll(List<TransactionModel> models) async {
    if (models.isEmpty) return;
    final database = await _database;
    await database.transaction((txn) async {
      final fingerprints = models.map((model) => model.importFingerprint).nonNulls.toList(growable: false);
      if ((await _findImportFingerprints(txn, fingerprints)).isNotEmpty) {
        throw const RuleViolationException(
          'Some of these rows were already imported.',
          code: AppErrorCode.statementDuplicate,
        );
      }
      for (final model in models) {
        await _transactions.insert(txn, model.toMap());
      }
    });
  }

  /// The [fingerprints] already stored as `import_fingerprint`.
  Future<Set<String>> findImportFingerprints(List<String> fingerprints) async =>
      _findImportFingerprints(await _database, fingerprints);

  Future<Set<String>> _findImportFingerprints(DatabaseExecutor db, List<String> fingerprints) async {
    final found = <String>{};
    // SQLite 3.18 allows at most 999 bound parameters per statement.
    for (var start = 0; start < fingerprints.length; start += 500) {
      final chunk = fingerprints.sublist(start, (start + 500).clamp(0, fingerprints.length));
      final rows = await db.query(
        'transactions',
        columns: ['import_fingerprint'],
        where: 'import_fingerprint IN (${List.filled(chunk.length, '?').join(', ')})',
        whereArgs: chunk,
      );
      found.addAll(rows.map((row) => row['import_fingerprint'] as String));
    }
    return found;
  }

  /// Inserts an automated row unless its `automation_fingerprint` exists
  /// (the same effect as `ConflictAlgorithm.ignore`, but the outbox records
  /// only rows that were inserted). Returns whether it was inserted.
  Future<bool> insertAutomated(TransactionModel model) async {
    final database = await _database;
    return database.transaction((txn) async {
      final existing = await txn.query(
        'transactions',
        columns: ['id'],
        where: 'automation_fingerprint = ? OR id = ?',
        whereArgs: [model.automationFingerprint, model.id],
      );
      if (existing.isNotEmpty) return false;
      await _transactions.insert(txn, model.toMap());
      return true;
    });
  }

  /// Returns false when the transaction doesn't exist. Throws
  /// [RuleViolationException] for transfer legs or a kind change.
  /// Automation details are never changed here.
  Future<bool> update(TransactionModel model) async {
    final database = await _database;

    return database.transaction((txn) async {
      final kind = await _kindOf(txn, model.id);
      if (kind == null) return false;
      if (kind == 'transfer') {
        throw const RuleViolationException(
          'This is part of a transfer. Edit the transfer instead.',
          code: AppErrorCode.transferLegEdit,
        );
      }
      if (kind != model.kind) {
        throw const RuleViolationException(
          'A transaction’s kind can’t be changed.',
          code: AppErrorCode.transactionKindLocked,
        );
      }

      final values = model.toMap()
        ..remove('kind')
        ..remove('automation_type')
        ..remove('automation_fingerprint')
        ..remove('scheduled_transaction_id')
        ..remove('import_fingerprint');
      return _transactions.update(txn, model.id, values);
    });
  }

  Future<bool> delete(Uint8List id) async {
    final database = await _database;

    return database.transaction((txn) async {
      final kind = await _kindOf(txn, id);
      if (kind == null) return false;
      if (kind == 'transfer') {
        throw const RuleViolationException(
          'This is part of a transfer. Delete the transfer instead.',
          code: AppErrorCode.transferLegDelete,
        );
      }
      return _transactions.delete(txn, id);
    });
  }

  /// [from] (inclusive) and [to] (exclusive) are local `YYYY-MM-DDTHH:MM:SS`.
  Future<List<TransferModel>> getTransfers({String? from, String? to}) async {
    final database = await _database;
    final where = <String>[];
    final args = <Object>[];
    if (from != null) {
      where.add('s.occurred_at >= ?');
      args.add(from);
    }
    if (to != null) {
      where.add('s.occurred_at < ?');
      args.add(to);
    }
    final rows = await database.rawQuery(
      '$_transferSelect ${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'} ORDER BY s.occurred_at DESC, tr.id DESC;',
      args,
    );
    return rows.map(TransferModel.fromMap).toList(growable: false);
  }

  Future<TransferModel?> getTransfer(Uint8List id) async {
    final database = await _database;
    final rows = await database.rawQuery('$_transferSelect WHERE tr.id = ?;', [id]);
    return rows.isEmpty ? null : TransferModel.fromMap(rows.first);
  }

  Future<TransferModel?> getTransferByTransactionId(Uint8List transactionId) async {
    final database = await _database;
    final rows = await database.rawQuery(
      '$_transferSelect WHERE tr.source_transaction_id = ?1 OR tr.destination_transaction_id = ?1;',
      [transactionId],
    );
    return rows.isEmpty ? null : TransferModel.fromMap(rows.first);
  }

  Future<void> insertTransfer(TransferModel model) async {
    final database = await _database;

    await database.transaction((txn) async {
      final (sourceCategory, destinationCategory) = await _placeCategory(txn, model);
      await _transactions.insert(txn, model.sourceLeg(sourceCategory));
      await _transactions.insert(txn, model.destinationLeg(destinationCategory));
      await _transfers.insert(txn, {
        'id': model.id,
        'source_transaction_id': model.sourceTransactionId,
        'destination_transaction_id': model.destinationTransactionId,
      });
    });
  }

  /// Rewrites both legs. Leg IDs stay the same as the stored ones.
  Future<bool> updateTransfer(TransferModel model) async {
    final database = await _database;

    return database.transaction((txn) async {
      final legs = await _legsOf(txn, model.id);
      if (legs == null) return false;

      final stored = TransferModel(
        id: model.id,
        sourceTransactionId: legs.source,
        destinationTransactionId: legs.destination,
        sourceAccountId: model.sourceAccountId,
        destinationAccountId: model.destinationAccountId,
        amount: model.amount,
        occurredAt: model.occurredAt,
        description: model.description,
        note: model.note,
        categoryId: model.categoryId,
      );
      final (sourceCategory, destinationCategory) = await _placeCategory(txn, stored);
      await _transactions.update(txn, legs.source, stored.sourceLeg(sourceCategory));
      await _transactions.update(txn, legs.destination, stored.destinationLeg(destinationCategory));
      await _transfers.update(txn, model.id, const {});
      return true;
    });
  }

  Future<bool> deleteTransfer(Uint8List id) async {
    final database = await _database;

    return database.transaction((txn) async {
      final legs = await _legsOf(txn, id);
      if (legs == null) return false;

      await _transfers.delete(txn, id);
      await _transactions.delete(txn, legs.source);
      await _transactions.delete(txn, legs.destination);
      return true;
    });
  }

  Future<String?> _kindOf(DatabaseExecutor db, Uint8List id) async {
    final rows = await db.query('transactions', columns: ['kind'], where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : rows.first['kind'] as String;
  }

  Future<({Uint8List source, Uint8List destination})?> _legsOf(DatabaseExecutor db, Uint8List transferId) async {
    final rows = await db.query(
      'transfers',
      columns: ['source_transaction_id', 'destination_transaction_id'],
      where: 'id = ?',
      whereArgs: [transferId],
    );
    if (rows.isEmpty) return null;
    return (
      source: rows.first['source_transaction_id'] as Uint8List,
      destination: rows.first['destination_transaction_id'] as Uint8List,
    );
  }

  /// Puts the category on the on-budget leg of a budget-crossing transfer.
  /// Returns (source leg category, destination leg category).
  Future<(Uint8List?, Uint8List?)> _placeCategory(DatabaseExecutor db, TransferModel model) async {
    final sourceOnBudget = await _isOnBudget(db, model.sourceAccountId);
    final destinationOnBudget = await _isOnBudget(db, model.destinationAccountId);

    if (sourceOnBudget == destinationOnBudget) {
      if (model.categoryId != null) {
        throw const RuleViolationException(
          'This transfer stays within the same side of the budget, so it has no category.',
          code: AppErrorCode.transferWithinBudgetHasNoCategory,
        );
      }
      return (null, null);
    }
    if (model.categoryId == null) {
      throw const RuleViolationException(
        'This transfer moves money across the budget, so it needs a category.',
        code: AppErrorCode.transferAcrossBudgetNeedsCategory,
      );
    }
    return sourceOnBudget ? (model.categoryId, null) : (null, model.categoryId);
  }

  Future<bool> _isOnBudget(DatabaseExecutor db, Uint8List accountId) async {
    final rows = await db.query('accounts', columns: ['type'], where: 'id = ?', whereArgs: [accountId]);
    if (rows.isEmpty) throw StateError('Account not found');
    final type = rows.first['type'] as String;
    return type == 'cash' || type == 'credit';
  }
}
