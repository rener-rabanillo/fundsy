import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';
import 'package:fundsy/core/database/app_database.dart';
import 'package:fundsy/features/budgets/data/models/budget_model.dart';

class BudgetLocalDatasource {
  const BudgetLocalDatasource(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<Database> get _database => _appDatabase.database;

  /// Funded, spent and carried over per expense category. `?1` is the month
  /// (`YYYY-MM`). The carry-over is all funding before the month minus all
  /// spending before it, so unspent funds roll over and overspending carries
  /// forward as an overdraft.
  static const String _select = '''
    SELECT
      c.id AS category_id,
      c.name AS category_name,
      c.icon AS category_icon,
      c.color AS category_color,
      ?1 AS month,
      COALESCE(ba.amount_funded, 0) AS amount_funded,
      COALESCE(s.amount_spent, 0) AS amount_spent,
      COALESCE((
        SELECT SUM(p.amount_funded) FROM monthly_budget_allocations p WHERE p.category_id = c.id AND p.month < ?1
      ), 0) - COALESCE((
        SELECT SUM(ps.amount_spent) FROM category_monthly_spending ps WHERE ps.category_id = c.id AND ps.month < ?1
      ), 0) AS carry_over
    FROM categories c
    LEFT JOIN monthly_budget_allocations ba ON ba.category_id = c.id AND ba.month = ?1
    LEFT JOIN category_monthly_spending s ON s.category_id = c.id AND s.month = ?1
  ''';

  /// Visible expense categories only. [month] is `YYYY-MM`.
  Future<List<BudgetModel>> getForMonth(String month) async {
    final database = await _database;
    final rows = await database.rawQuery(
      "$_select WHERE c.type = 'expense' AND c.is_hidden = 0 ORDER BY c.name COLLATE NOCASE ASC;",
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
