import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';
import 'package:fundsy/core/database/app_database.dart';
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/core/domain/id_generator.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/core/sync/sync_outbox.dart';
import 'package:fundsy/features/categories/data/models/category_model.dart';

class CategoryLocalDatasource {
  CategoryLocalDatasource(this._appDatabase, {SyncOutbox outbox = const SyncOutbox()})
    : _categories = SyncedTable('categories', SyncEntityType.category, outbox: outbox),
      _allocations = SyncedTable('monthly_budget_allocations', SyncEntityType.budgetAllocation, outbox: outbox),
      _transactions = SyncedTable('transactions', SyncEntityType.transaction, outbox: outbox),
      _scheduled = SyncedTable('scheduled_transactions', SyncEntityType.scheduledTransaction, outbox: outbox);

  final AppDatabase _appDatabase;
  final SyncedTable _categories;
  final SyncedTable _allocations;
  final SyncedTable _transactions;
  final SyncedTable _scheduled;

  Future<Database> get _database => _appDatabase.database;

  Future<List<CategoryModel>> getAll() async {
    final database = await _database;
    final rows = await database.query('categories', orderBy: 'type ASC, name COLLATE NOCASE ASC');
    return rows.map(CategoryModel.fromMap).toList(growable: false);
  }

  Future<CategoryModel?> getById(Uint8List id) async {
    final database = await _database;
    final rows = await database.query('categories', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : CategoryModel.fromMap(rows.first);
  }

  Future<void> insert(CategoryModel model) async {
    final database = await _database;
    await database.transaction((txn) => _categories.insert(txn, model.toMap()));
  }

  /// Inserts each model whose id isn't stored yet, in one transaction (an
  /// outbox row for each insert only).
  Future<void> insertMissing(List<CategoryModel> models) async {
    final database = await _database;
    await database.transaction((txn) async {
      for (final model in models) {
        final found = await txn.query('categories', columns: ['id'], where: 'id = ?', whereArgs: [model.id], limit: 1);
        if (found.isEmpty) await _categories.insert(txn, model.toMap());
      }
    });
  }

  /// Returns false when the category doesn't exist. Throws
  /// [RuleViolationException] when the type differs.
  Future<bool> update(CategoryModel model) async {
    final database = await _database;

    return database.transaction((txn) async {
      final rows = await txn.query('categories', columns: ['type'], where: 'id = ?', whereArgs: [model.id]);
      if (rows.isEmpty) return false;
      if (rows.first['type'] != model.type) {
        throw const RuleViolationException(
          'A category’s type can’t be changed.',
          code: AppErrorCode.categoryTypeLocked,
        );
      }
      return _categories.update(txn, model.id, model.toMap()..remove('type'));
    });
  }

  Future<bool> hide(Uint8List id, int value) async {
    final database = await _database;
    return database.transaction((txn) => _categories.update(txn, id, {'is_hidden': value}));
  }

  /// How many transactions use the category.
  Future<int> countTransactions(Uint8List id) async {
    final database = await _database;
    return Sqflite.firstIntValue(
      await database.rawQuery('SELECT COUNT(*) FROM transactions WHERE category_id = ?;', [id]),
    )!;
  }

  /// Hard delete.
  ///
  /// Without [replacementId] it is blocked by transactions, scheduled
  /// transactions and earned-interest settings that use the category, and its
  /// budget allocations are deleted, which returns their funding to the money
  /// bag.
  ///
  /// With [replacementId] (a category of the same type) its transactions and
  /// scheduled transactions move to the replacement first, and each month's
  /// budget funding is added to the replacement's funding for that month.
  /// Earned-interest settings still block the delete.
  Future<bool> delete(Uint8List id, {Uint8List? replacementId}) async {
    final database = await _database;

    return database.transaction((txn) async {
      final rows = await txn.query('categories', columns: ['type'], where: 'id = ?', whereArgs: [id]);
      if (rows.isEmpty) return false;

      if (replacementId != null) {
        await _moveDataTo(txn, id, rows.first['type'] as String, replacementId);
      }

      await _ensureUnused(txn, id, 'transactions', 'category_id', 'transaction record', 'transactions');
      await _ensureUnused(
        txn,
        id,
        'scheduled_transactions',
        'category_id',
        'scheduled transaction',
        'scheduledTransactions',
      );
      await _ensureUnused(
        txn,
        id,
        'cash_accounts',
        'interest_category_id',
        'account’s earned interest setting',
        'earnedInterest',
      );

      final allocations = await txn.query(
        'monthly_budget_allocations',
        columns: ['id'],
        where: 'category_id = ?',
        whereArgs: [id],
      );
      for (final row in allocations) {
        await _allocations.delete(txn, row['id'] as Uint8List);
      }

      return _categories.delete(txn, id);
    });
  }

  Future<void> _moveDataTo(Transaction txn, Uint8List id, String type, Uint8List replacementId) async {
    final replacement = await txn.query('categories', columns: ['type'], where: 'id = ?', whereArgs: [replacementId]);
    if (replacement.isEmpty) throw StateError('Replacement category not found.');
    if (replacement.first['type'] != type) {
      throw const RuleViolationException(
        'Pick a category of the same type.',
        code: AppErrorCode.replacementTypeMismatch,
      );
    }

    for (final (table, synced) in [('transactions', _transactions), ('scheduled_transactions', _scheduled)]) {
      final using = await txn.query(table, columns: ['id'], where: 'category_id = ?', whereArgs: [id]);
      for (final row in using) {
        await synced.update(txn, row['id'] as Uint8List, {'category_id': replacementId});
      }
    }

    final allocations = await txn.query(
      'monthly_budget_allocations',
      columns: ['month', 'amount_funded'],
      where: 'category_id = ? AND amount_funded > 0',
      whereArgs: [id],
    );
    for (final row in allocations) {
      final month = row['month'] as String;
      final amount = row['amount_funded'] as int;
      final existing = await txn.query(
        'monthly_budget_allocations',
        columns: ['id', 'amount_funded'],
        where: 'category_id = ? AND month = ?',
        whereArgs: [replacementId, month],
      );
      if (existing.isEmpty) {
        await _allocations.insert(txn, {
          'id': DbCodecs.encodeId(IdGenerator.newId()),
          'category_id': replacementId,
          'month': month,
          'amount_funded': amount,
        });
      } else {
        await _allocations.update(txn, existing.first['id'] as Uint8List, {
          'amount_funded': (existing.first['amount_funded'] as int) + amount,
        });
      }
    }
  }

  /// [usage] names what uses the category in the error (`transactions`,
  /// `scheduledTransactions` or `earnedInterest`).
  Future<void> _ensureUnused(
    DatabaseExecutor db,
    Uint8List id,
    String table,
    String column,
    String noun,
    String usage,
  ) async {
    final count = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM $table WHERE $column = ?;', [id]))!;
    if (count > 0) {
      throw DependencyException(
        'Category is used in $count $noun${count > 1 ? 's' : ''}.',
        code: AppErrorCode.categoryInUse,
        args: {'count': count, 'usage': usage},
      );
    }
  }
}
