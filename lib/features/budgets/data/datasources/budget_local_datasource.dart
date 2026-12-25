import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';
import 'package:fundsy/core/database/app_database.dart';
import 'package:fundsy/core/database/database_schema.dart';
import 'package:fundsy/features/budgets/data/models/budget_model.dart';

class BudgetLocalDatasource {
  const BudgetLocalDatasource(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<Database> get _database => _appDatabase.database;

  /// Funded, spent and carried over per expense category. `?1` is the month
  /// (`YYYY-MM`). The carry-over is the funding before the month (less the
  /// leftovers removals gave back, up to the month's start) minus the spending before it, both from the start of
  /// the budget's current period (it restarts when a removed budget is added
  /// again), so unspent funds roll over and overspending carries forward as an
  /// overdraft.
  static final String _select =
      '''
    SELECT
      c.id AS category_id,
      c.name AS category_name,
      c.icon AS category_icon,
      c.color AS category_color,
      c.is_hidden AS category_is_hidden,
      ?1 AS month,
      COALESCE(ba.amount_funded, 0) AS amount_funded,
      COALESCE(s.amount_spent, 0) AS amount_spent,
      COALESCE((
        SELECT SUM((CASE WHEN p.month < ?1 THEN p.amount_funded ELSE 0 END) - p.amount_released)
        FROM monthly_budget_allocations p
        WHERE p.category_id = c.id AND p.month <= ?1 AND p.month >= ${DatabaseSchema.budgetPeriodStart('c.id', '?1')}
      ), 0) - COALESCE((
        SELECT SUM(ps.amount_spent) FROM category_monthly_spending ps
        WHERE ps.category_id = c.id AND ps.month < ?1 AND ps.month >= ${DatabaseSchema.budgetPeriodStart('c.id', '?1')}
      ), 0) AS carry_over
    FROM categories c
    LEFT JOIN monthly_budget_allocations ba ON ba.category_id = c.id AND ba.month = ?1
    LEFT JOIN category_monthly_spending s ON s.category_id = c.id AND s.month = ?1
  ''';

  /// The budgets the user added, hidden categories included (their funds are
  /// out of the money bag, so they must stay visible: user, 2026-12-25): the
  /// category's latest allocation row in [month] or earlier exists (so a
  /// budget carries over) and doesn't end the budget (a removal, which keeps
  /// earlier months). [month] is `YYYY-MM`.
  Future<List<BudgetModel>> getForMonth(String month) async {
    final database = await _database;
    final rows = await database.rawQuery(
      '''
      $_select
      WHERE c.type = 'expense'
        AND (
          SELECT a.ends_budget FROM monthly_budget_allocations a
          WHERE a.category_id = c.id AND a.month <= ?1 ORDER BY a.month DESC LIMIT 1
        ) = 0
      ORDER BY c.name COLLATE NOCASE ASC;
    ''',
      [month],
    );
    return rows.map(BudgetModel.fromMap).toList(growable: false);
  }

  /// One expense category, hidden or not. [month] is `YYYY-MM`.
  Future<BudgetModel?> getOne(Uint8List categoryId, String month) async {
    final database = await _database;
    final rows = await database.rawQuery("$_select WHERE c.type = 'expense' AND c.id = ?2;", [month, categoryId]);
    return rows.isEmpty ? null : BudgetModel.fromMap(rows.first);
  }
}
