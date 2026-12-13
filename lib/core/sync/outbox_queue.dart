import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';
import 'package:fundsy/core/database/app_database.dart';
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/core/sync/sync_remote_datasource.dart';

/// The read/acknowledge side of `sync_outbox`, used by the sync service.
/// (Writes are recorded by `SyncOutbox` alongside each change.)
class OutboxQueue {
  const OutboxQueue(this._appDatabase);

  final AppDatabase _appDatabase;

  static const String _table = 'sync_outbox';

  Future<Database> get _database => _appDatabase.database;

  Future<int> countPending() async {
    final database = await _database;
    return Sqflite.firstIntValue(
          await database.rawQuery("SELECT COUNT(*) FROM $_table WHERE operation_status IN ('pending', 'failed');"),
        ) ??
        0;
  }

  /// Every operation the server hasn't accepted yet, whatever its status.
  Future<int> countUnsent() async {
    final database = await _database;
    return Sqflite.firstIntValue(await database.rawQuery('SELECT COUNT(*) FROM $_table;')) ?? 0;
  }

  /// Marks up to [limit] of the oldest pending (or failed) operations as
  /// `processing` and returns them. Failed operations are retried while they
  /// have fewer than [maxAttempts] attempts.
  Future<List<OutboxOperation>> claim({int limit = 100, int maxAttempts = 10}) async {
    final database = await _database;
    return database.transaction((txn) async {
      final rows = await txn.query(
        _table,
        where: "operation_status = 'pending' OR (operation_status = 'failed' AND attempts < ?)",
        whereArgs: [maxAttempts],
        orderBy: 'created_at ASC',
        limit: limit,
      );
      for (final row in rows) {
        await txn.update(
          _table,
          {'operation_status': 'processing', 'updated_at': DbCodecs.utcNow()},
          where: 'operation_id = ?',
          whereArgs: [row['operation_id']],
        );
      }
      return [
        for (final row in rows)
          OutboxOperation(
            operationId: row['operation_id'] as Uint8List,
            operationType: row['operation_type'] as String,
            entityType: row['entity_type'] as String,
            entityId: row['entity_id'] as Uint8List,
            payload: row['payload'] as String?,
            baseVersion: row['base_version'] as int,
            attempts: row['attempts'] as int,
          ),
      ];
    });
  }

  /// Applies the server's results to claimed operations: accepted ones are
  /// removed, failed ones counted for a retry. Conflicts stay `processing`
  /// for `SyncStore.resolveConflicts` (if the app dies first, [releaseStale]
  /// returns them to `pending`, and the next push gets the conflict again).
  Future<void> complete(List<OutboxOperation> operations, List<SyncResult> results, {String? error}) async {
    final database = await _database;
    await database.transaction((txn) async {
      for (var index = 0; index < operations.length; index++) {
        final id = operations[index].operationId;
        final outcome = index < results.length ? results[index].outcome : SyncOutcome.failed;
        switch (outcome) {
          case SyncOutcome.accepted:
            await txn.delete(_table, where: 'operation_id = ?', whereArgs: [id]);
          case SyncOutcome.conflict:
            break;
          case SyncOutcome.failed:
            await txn.rawUpdate(
              "UPDATE $_table SET operation_status = 'failed', attempts = attempts + 1, last_error = ?, updated_at = ? "
              'WHERE operation_id = ?;',
              [error, DbCodecs.utcNow(), id],
            );
        }
      }
    });
  }

  /// Puts claimed operations back as they were (the push never happened).
  Future<void> release(List<OutboxOperation> operations) => _reset(where: 'operation_id = ?', ids: operations);

  /// Returns operations stuck in `processing` for over 10 minutes (the app
  /// was killed mid-push) to `pending`. Recent ones may belong to a push
  /// running in the other isolate (foreground vs. background worker). Rows
  /// left as `conflict` by app versions that didn't resolve conflicts are
  /// pushed again too.
  Future<void> releaseStale() async {
    final database = await _database;
    await database.update(
      _table,
      {'operation_status': 'pending'},
      where:
          "operation_status = 'conflict' OR "
          "(operation_status = 'processing' AND updated_at < strftime('%Y-%m-%dT%H:%M:%fZ', 'now', '-10 minutes'))",
    );
  }

  Future<void> _reset({required String where, required List<OutboxOperation> ids}) async {
    final database = await _database;
    await database.transaction((txn) async {
      for (final operation in ids) {
        await txn.update(
          _table,
          {'operation_status': operation.attempts == 0 ? 'pending' : 'failed'},
          where: where,
          whereArgs: [operation.operationId],
        );
      }
    });
  }
}
