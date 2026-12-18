import 'package:sqflite/sqflite.dart';

import 'database_schema.dart';

/// Upgrades an existing database one version at a time. A new install runs
/// `onCreate` with the latest [DatabaseSchema] instead, so every step here must
/// leave the database exactly as `onCreate` would.
///
/// SQL must run on Android 8's SQLite 3.18: no `DROP COLUMN`/`RENAME COLUMN`,
/// so a changed CHECK constraint means rebuilding the table.
abstract final class DatabaseMigrations {
  static const int latestVersion = 6;

  static Future<void> upgrade(Database db, int oldVersion, int newVersion) async {
    for (var version = oldVersion + 1; version <= newVersion; version++) {
      await db.transaction((txn) => _steps[version]!(txn));
    }
  }

  static final Map<int, Future<void> Function(Transaction txn)> _steps = {
    2: _toVersion2,
    3: _toVersion3,
    4: _toVersion4,
    5: _toVersion5,
    6: _toVersion6,
  };

  /// Version 2: the `profile` table (moved out of SharedPreferences) and the
  /// `profile` and `preferences` outbox entity types.
  static Future<void> _toVersion2(Transaction txn) async {
    await txn.execute(DatabaseSchema.profileTable);

    await txn.execute('ALTER TABLE sync_outbox RENAME TO sync_outbox_v1;');
    await txn.execute(DatabaseSchema.syncOutboxTable);
    await txn.execute('INSERT INTO sync_outbox SELECT * FROM sync_outbox_v1;');
    await txn.execute('DROP TABLE sync_outbox_v1;');
    for (final index in DatabaseSchema.indexes.where((statement) => statement.contains(' ON sync_outbox '))) {
      await txn.execute(index);
    }
  }

  /// Version 3: `transactions.import_fingerprint`, so a bank statement row
  /// can't be imported twice. `ADD COLUMN` can't be UNIQUE, so a partial
  /// unique index enforces it.
  static Future<void> _toVersion3(Transaction txn) async {
    await txn.execute('ALTER TABLE transactions ADD COLUMN ${DatabaseSchema.transactionsImportFingerprintColumn};');
    await txn.execute(DatabaseSchema.transactionsImportFingerprintIndex);
  }

  /// Version 4: `sync_state`, which holds the pull cursor.
  static Future<void> _toVersion4(Transaction txn) => txn.execute(DatabaseSchema.syncStateTable);

  /// Version 5: credit accounts left the budget, so only `cash` accounts are
  /// on-budget in `all_accounts` and `category_monthly_spending`. Views are
  /// `CREATE … IF NOT EXISTS`, so the changed ones are dropped and rebuilt.
  static Future<void> _toVersion5(Transaction txn) async {
    await txn.execute('DROP VIEW IF EXISTS all_accounts;');
    await txn.execute('DROP VIEW IF EXISTS category_monthly_spending;');
    for (final view in DatabaseSchema.views) {
      await txn.execute(view);
    }
  }

  /// Version 6: a budget can be removed from a month on, keeping earlier
  /// months. `monthly_budget_allocations` gets `ends_budget` and
  /// `amount_released` (added last, as on fresh installs), and `money_bag`
  /// adds released amounts back.
  ///
  /// Budget rows pulled before this version lost those two columns (the
  /// pull keeps only the table's columns), and a later pull skips them as not
  /// newer. So the next pull starts from 0 and replaces every budget row
  /// (`SyncStore.refreshKey`; rows waiting to be uploaded still win).
  static Future<void> _toVersion6(Transaction txn) async {
    await txn.execute(
      'ALTER TABLE monthly_budget_allocations ADD COLUMN ${DatabaseSchema.budgetAllocationsEndsBudgetColumn};',
    );
    await txn.execute(
      'ALTER TABLE monthly_budget_allocations ADD COLUMN ${DatabaseSchema.budgetAllocationsAmountReleasedColumn};',
    );
    await txn.execute('DROP VIEW IF EXISTS money_bag;');
    for (final view in DatabaseSchema.views) {
      await txn.execute(view);
    }
    await txn.execute("DELETE FROM sync_state WHERE key = 'pull_cursor';");
    await txn.execute("INSERT OR REPLACE INTO sync_state (key, value) VALUES ('refresh_budget_allocation', 1);");
  }
}
