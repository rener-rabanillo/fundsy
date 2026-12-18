import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';
import 'package:fundsy/core/database/app_database.dart';
import 'package:fundsy/core/database/database_schema.dart';
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/core/domain/id_generator.dart';
import 'package:fundsy/core/domain/year_month.dart';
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

  /// Starts a budget for the expense category [categoryId] in [month]
  /// (`YYYY-MM`), funded with [amount] minor units (0 or more) from the money
  /// bag, in one database transaction. A budget removed earlier starts a new
  /// period (a fresh carry-over). Throws [RuleViolationException] when the
  /// category already has a budget in that month or isn't an expense
  /// category, and [InsufficientFundsException] when the money bag is short.
  Future<void> createBudget(Uint8List categoryId, String month, int amount) async {
    final database = await _database;

    await database.transaction((txn) async {
      final categories = await txn.query('categories', columns: ['type'], where: 'id = ?', whereArgs: [categoryId]);
      if (categories.isEmpty) throw StateError('Category not found: ${DbCodecs.decodeId(categoryId)}');
      if (categories.first['type'] != 'expense') {
        throw const RuleViolationException(
          'Only expense categories can be budgeted.',
          code: AppErrorCode.onlyExpenseBudgets,
        );
      }
      if (await _isActive(txn, categoryId, month)) {
        throw const RuleViolationException('This category already has a budget.', code: AppErrorCode.budgetExists);
      }
      if (amount > 0) await _withdraw(txn, const MoneyBagLocationModel(), amount);

      final ended = await _allocation(txn, categoryId, month);
      if (ended != null) {
        // The budget was removed from this month on: that row starts it again.
        await _allocations.update(txn, ended.id, {'ends_budget': 0, 'amount_funded': amount});
      } else {
        await _allocations.insert(txn, {
          'id': DbCodecs.encodeId(IdGenerator.newId()),
          'category_id': categoryId,
          'month': month,
          'amount_funded': amount,
        });
      }
    });
  }

  /// Removes the budget of [categoryId] from [month] (`YYYY-MM`) on, keeping
  /// earlier months as they were. The allocation rows from [month] on are
  /// deleted (their funding goes back to the money bag) and, when the budget
  /// had earlier months, [month] gets a row that ends it (`ends_budget`),
  /// holding the unspent carry-over it gave back too (`amount_released`).
  /// Its transactions and the category stay. Refused
  /// ([RuleViolationException]) while the category has transactions in
  /// [month] on on-budget accounts (the ones the budget lists). Returns the
  /// minor units the money bag got back, or null when the category has no
  /// budget in [month].
  Future<int?> removeBudget(Uint8List categoryId, String month) async {
    final database = await _database;

    return database.transaction((txn) async {
      final next = YearMonth.parse(month).next;
      final used = Sqflite.firstIntValue(
        await txn.rawQuery(
          '''
          SELECT COUNT(*) FROM transactions t
          JOIN accounts a ON a.id = t.account_id
          WHERE t.category_id = ? AND a.type = 'cash' AND t.occurred_at >= ? AND t.occurred_at < ?;
          ''',
          [categoryId, '$month-01', '$next-01'],
        ),
      )!;
      if (used > 0) {
        throw RuleViolationException(
          'This budget has transactions in $month.',
          code: AppErrorCode.budgetHasTransactions,
          args: {'count': used, 'month': month},
        );
      }

      if (!await _isActive(txn, categoryId, month)) return null;

      final period = await txn.rawQuery(
        '''
        SELECT
          COALESCE((
            SELECT SUM((CASE WHEN p.month < ?2 THEN p.amount_funded ELSE 0 END) - p.amount_released)
            FROM monthly_budget_allocations p
            WHERE p.category_id = ?1 AND p.month <= ?2 AND p.month >= $_periodStart
          ), 0) - COALESCE((
            SELECT SUM(ps.amount_spent) FROM category_monthly_spending ps
            WHERE ps.category_id = ?1 AND ps.month < ?2 AND ps.month >= $_periodStart
          ), 0) AS carry_over,
          EXISTS (
            SELECT 1 FROM monthly_budget_allocations b
            WHERE b.category_id = ?1 AND b.month < ?2 AND b.month >= $_periodStart
          ) AS has_earlier;
        ''',
        [categoryId, month],
      );
      final carryOver = period.first['carry_over'] as int;
      final hasEarlier = period.first['has_earlier'] == 1;
      final released = hasEarlier && carryOver > 0 ? carryOver : 0;

      final rows = await txn.query(
        'monthly_budget_allocations',
        columns: ['id', 'month', 'amount_funded', 'amount_released'],
        where: 'category_id = ? AND month >= ?',
        whereArgs: [categoryId, month],
      );
      // What the money bag gets back: the funding of the rows taken away, less
      // what earlier removals had already given back through them, plus what
      // the end row gives back.
      var returned = 0;
      Uint8List? sameMonth;
      var sameMonthReleased = 0;
      for (final row in rows) {
        returned += (row['amount_funded'] as int) - (row['amount_released'] as int);
        if (row['month'] == month) {
          sameMonth = row['id'] as Uint8List;
          sameMonthReleased = row['amount_released'] as int;
        } else {
          await _allocations.delete(txn, row['id'] as Uint8List);
        }
      }

      if (!hasEarlier) {
        // Nothing earlier to keep: the budget simply goes away.
        if (sameMonth != null) await _allocations.delete(txn, sameMonth);
        return returned;
      }
      final end = {'ends_budget': 1, 'amount_funded': 0, 'amount_released': released + sameMonthReleased};
      if (sameMonth != null) {
        // Turned into the end row rather than deleted and re-added, so the
        // server never sees two rows for one category and month.
        await _allocations.update(txn, sameMonth, end);
      } else {
        await _allocations.insert(txn, {
          'id': DbCodecs.encodeId(IdGenerator.newId()),
          'category_id': categoryId,
          'month': month,
          ...end,
        });
      }
      return returned + released + sameMonthReleased;
    });
  }

  static final String _periodStart = DatabaseSchema.budgetPeriodStart('?1', '?2');

  /// Whether [categoryId] is a budget in [month]: its latest allocation row
  /// up to then exists and doesn't end the budget.
  Future<bool> _isActive(DatabaseExecutor db, Uint8List categoryId, String month) async {
    final rows = await db.query(
      'monthly_budget_allocations',
      columns: ['ends_budget'],
      where: 'category_id = ? AND month <= ?',
      whereArgs: [categoryId, month],
      orderBy: 'month DESC',
      limit: 1,
    );
    return rows.isNotEmpty && rows.first['ends_budget'] == 0;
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
          // Funding a month the budget was removed from starts it again.
          await _allocations.update(txn, allocation.id, {
            'amount_funded': allocation.funded + amount,
            'ends_budget': 0,
          });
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
