import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';
import 'package:fundsy/core/database/app_database.dart';
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/core/domain/id_generator.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/core/sync/sync_outbox.dart';
import 'package:fundsy/features/plan/data/models/fund_location_model.dart';

class PlanLocalDatasource {
  PlanLocalDatasource(this._appDatabase, {SyncOutbox outbox = const SyncOutbox()})
    : _allocations = SyncedTable('monthly_budget_allocations', SyncEntityType.budgetAllocation, outbox: outbox),
      _goals = SyncedTable('goals', SyncEntityType.goal, outbox: outbox);

  final AppDatabase _appDatabase;
  final SyncedTable _allocations;
  final SyncedTable _goals;

  Future<Database> get _database => _appDatabase.database;

  Future<int> getMoneyBag() async {
    final database = await _database;
    return _moneyBag(database);
  }

  /// Withdraws from [from] and deposits into [to] in one database
  /// transaction. [amount] is positive minor units.
  Future<void> moveFunds(FundLocationModel from, FundLocationModel to, int amount) async {
    final database = await _database;

    await database.transaction((txn) async {
      await _withdraw(txn, from, amount);
      await _deposit(txn, to, amount);
    });
  }

  Future<void> _withdraw(Transaction txn, FundLocationModel from, int amount) async {
    switch (from) {
      case MoneyBagLocationModel():
        if (await _moneyBag(txn) < amount) {
          throw const InsufficientFundsException(
            'There isn’t enough money in the money bag.',
            code: AppErrorCode.moneyBagShort,
          );
        }
      case BudgetLocationModel(:final categoryId, :final month):
        final allocation = await _allocation(txn, categoryId, month);
        if (allocation == null || allocation.funded < amount) {
          throw const InsufficientFundsException(
            'This budget doesn’t have enough funds to move.',
            code: AppErrorCode.budgetShort,
          );
        }
        await _allocations.update(txn, allocation.id, {'amount_funded': allocation.funded - amount});
      case GoalLocationModel(:final goalId):
        final funded = await _goalFunded(txn, goalId);
        if (funded < amount) {
          throw const InsufficientFundsException(
            'This goal doesn’t have enough funds to move.',
            code: AppErrorCode.goalShort,
          );
        }
        await _goals.update(txn, goalId, {'amount_funded': funded - amount});
    }
  }

  Future<void> _deposit(Transaction txn, FundLocationModel to, int amount) async {
    switch (to) {
      case MoneyBagLocationModel():
        break;
      case BudgetLocationModel(:final categoryId, :final month):
        final categories = await txn.query('categories', columns: ['type'], where: 'id = ?', whereArgs: [categoryId]);
        if (categories.isEmpty) throw StateError('Category not found: ${DbCodecs.decodeId(categoryId)}');
        if (categories.first['type'] != 'expense') {
          throw const RuleViolationException(
            'Only expense categories can be budgeted.',
            code: AppErrorCode.onlyExpenseBudgets,
          );
        }
        final allocation = await _allocation(txn, categoryId, month);
        if (allocation == null) {
          await _allocations.insert(txn, {
            'id': DbCodecs.encodeId(IdGenerator.newId()),
            'category_id': categoryId,
            'month': month,
            'amount_funded': amount,
          });
        } else {
          await _allocations.update(txn, allocation.id, {'amount_funded': allocation.funded + amount});
        }
      case GoalLocationModel(:final goalId):
        final funded = await _goalFunded(txn, goalId);
        await _goals.update(txn, goalId, {'amount_funded': funded + amount});
    }
  }

  Future<int> _moneyBag(DatabaseExecutor db) async {
    final rows = await db.rawQuery('SELECT amount FROM money_bag;');
    return rows.first['amount'] as int;
  }

  Future<({Uint8List id, int funded})?> _allocation(DatabaseExecutor db, Uint8List categoryId, String month) async {
    final rows = await db.query(
      'monthly_budget_allocations',
      columns: ['id', 'amount_funded'],
      where: 'category_id = ? AND month = ?',
      whereArgs: [categoryId, month],
    );
    if (rows.isEmpty) return null;
    return (id: rows.first['id'] as Uint8List, funded: rows.first['amount_funded'] as int);
  }

  Future<int> _goalFunded(DatabaseExecutor db, Uint8List goalId) async {
    final rows = await db.query('goals', columns: ['amount_funded'], where: 'id = ?', whereArgs: [goalId]);
    if (rows.isEmpty) throw StateError('Goal not found: ${DbCodecs.decodeId(goalId)}');
    return rows.first['amount_funded'] as int;
  }
}
