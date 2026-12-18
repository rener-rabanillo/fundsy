import 'dart:typed_data';

import 'package:fundsy/core/database/app_database.dart';
import 'package:fundsy/core/sync/sync_outbox.dart';
import 'package:fundsy/features/categories/data/datasources/category_local_datasource.dart';

/// Erases the user's financial data from SQLite, recording a `delete` outbox
/// row for every synced record so the server and the other devices lose it
/// too (a record whose insert was never uploaded just drops out of the outbox).
class AppDataLocalDatasource {
  const AppDataLocalDatasource(this._appDatabase, {this._outbox = const SyncOutbox()});

  final AppDatabase _appDatabase;
  final SyncOutbox _outbox;

  /// Dependants first, so no delete is refused by a row that still uses the
  /// record (transactions before accounts and categories, accounts before
  /// the interest category, …). Same order as `SyncStore`'s pulled deletes.
  static const List<(String, SyncEntityType)> _synced = [
    ('transfers', SyncEntityType.transfer),
    ('transactions', SyncEntityType.transaction),
    ('reminders', SyncEntityType.reminder),
    ('monthly_budget_allocations', SyncEntityType.budgetAllocation),
    ('scheduled_transactions', SyncEntityType.scheduledTransaction),
    ('goals', SyncEntityType.goal),
    ('accounts', SyncEntityType.account),
    ('categories', SyncEntityType.category),
  ];

  /// This device's own notification tables (not synced).
  static const List<String> _deviceOnly = ['scheduled_notifications', 'notifications'];

  Future<void> eraseFinancialData() async {
    final database = await _appDatabase.database;
    await database.transaction((txn) async {
      for (final table in _deviceOnly) {
        await txn.delete(table);
      }
      for (final (table, entityType) in _synced) {
        final synced = SyncedTable(table, entityType, outbox: _outbox);
        for (final row in await txn.query(table, columns: ['id'])) {
          await synced.delete(txn, row['id'] as Uint8List);
        }
      }
      // The full default category list is seeded again afterwards.
      await txn.delete('sync_state', where: 'key = ?', whereArgs: [CategoryLocalDatasource.defaultsVersionKey]);
    });
  }
}
