import 'dart:convert';
import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/core/domain/id_generator.dart';

enum SyncEntityType {
  account('account'),
  category('category'),
  budgetAllocation('budget_allocation'),
  goal('goal'),
  transaction('transaction'),
  transfer('transfer'),
  scheduledTransaction('scheduled_transaction'),
  reminder('reminder'),
  profile('profile'),

  /// The app preferences (SharedPreferences), keyed by the profile id.
  preferences('preferences');

  const SyncEntityType(this.dbValue);

  final String dbValue;
}

enum SyncOperation { insert, update, delete }

/// Records local changes in `sync_outbox` for the (future) sync service.
///
/// Always call it with the same [DatabaseExecutor] (usually a `Transaction`)
/// that made the change, so the change and its outbox row commit together.
///
/// Each entity has at most one `pending` row, and later changes are merged
/// into it:
/// - insert + update → insert (latest payload)
/// - insert + delete → nothing (the server never saw it)
/// - update + update → update (latest payload, original base version)
/// - update + delete → delete
/// - delete + insert/update → update
class SyncOutbox {
  const SyncOutbox();

  static const String _table = 'sync_outbox';

  Future<void> recordInsert(
    DatabaseExecutor db,
    SyncEntityType entityType,
    Uint8List entityId,
    Map<String, Object?> row,
  ) => _record(db, entityType, entityId, SyncOperation.insert, row, 0);

  Future<void> recordUpdate(
    DatabaseExecutor db,
    SyncEntityType entityType,
    Uint8List entityId,
    Map<String, Object?> row, {
    required int baseVersion,
  }) => _record(db, entityType, entityId, SyncOperation.update, row, baseVersion);

  Future<void> recordDelete(
    DatabaseExecutor db,
    SyncEntityType entityType,
    Uint8List entityId, {
    required int baseVersion,
  }) => _record(db, entityType, entityId, SyncOperation.delete, null, baseVersion);

  Future<void> _record(
    DatabaseExecutor db,
    SyncEntityType entityType,
    Uint8List entityId,
    SyncOperation operation,
    Map<String, Object?>? row,
    int baseVersion,
  ) async {
    final payload = row == null ? null : encodePayload(row);
    final pending = await db.query(
      _table,
      columns: ['operation_id', 'operation_type'],
      where: "entity_type = ? AND entity_id = ? AND operation_status = 'pending'",
      whereArgs: [entityType.dbValue, entityId],
    );

    if (pending.isEmpty) {
      await db.insert(_table, {
        'operation_id': DbCodecs.encodeId(IdGenerator.newId()),
        'operation_type': operation.name,
        'entity_type': entityType.dbValue,
        'entity_id': entityId,
        'payload': payload,
        'base_version': baseVersion,
      });
      return;
    }

    final operationId = pending.first['operation_id'] as Uint8List;
    final existing = SyncOperation.values.byName(pending.first['operation_type'] as String);

    final SyncOperation? merged = switch ((existing, operation)) {
      (SyncOperation.insert, SyncOperation.delete) => null,
      (SyncOperation.insert, _) => SyncOperation.insert,
      (SyncOperation.update, SyncOperation.delete) => SyncOperation.delete,
      (SyncOperation.update, _) => SyncOperation.update,
      (SyncOperation.delete, SyncOperation.delete) => SyncOperation.delete,
      (SyncOperation.delete, _) => SyncOperation.update,
    };

    if (merged == null) {
      await db.delete(_table, where: 'operation_id = ?', whereArgs: [operationId]);
      return;
    }

    await db.update(
      _table,
      {
        'operation_type': merged.name,
        'payload': merged == SyncOperation.delete ? null : payload,
        'updated_at': DbCodecs.utcNow(),
      },
      where: 'operation_id = ?',
      whereArgs: [operationId],
    );
  }

  /// JSON-encodes a row. BLOB columns are UUIDs and become UUID strings.
  static String encodePayload(Map<String, Object?> row) => jsonEncode({
    for (final entry in row.entries) entry.key: entry.value is Uint8List ? DbCodecs.decodeId(entry.value) : entry.value,
  });
}

/// Writes one synced table row (with `id`, `version`, `updated_at` columns)
/// and records the change in the outbox. Pass the executor of the enclosing
/// database transaction.
class SyncedTable {
  const SyncedTable(this.table, this.entityType, {this.outbox = const SyncOutbox()});

  final String table;
  final SyncEntityType entityType;
  final SyncOutbox outbox;

  Future<void> insert(DatabaseExecutor db, Map<String, Object?> row) async {
    final id = row['id'] as Uint8List;
    await db.insert(table, row, conflictAlgorithm: ConflictAlgorithm.abort);
    await outbox.recordInsert(db, entityType, id, await selectRow(db, id));
  }

  /// Bumps the version. Returns false when no row has [id].
  Future<bool> update(DatabaseExecutor db, Uint8List id, Map<String, Object?> values) async {
    final version = await currentVersion(db, id);
    if (version == null) return false;

    await db.update(
      table,
      {...values, 'version': version + 1, 'updated_at': DbCodecs.utcNow()}..remove('id'),
      where: 'id = ?',
      whereArgs: [id],
    );
    await outbox.recordUpdate(db, entityType, id, await selectRow(db, id), baseVersion: version);
    return true;
  }

  /// Returns false when no row has [id].
  Future<bool> delete(DatabaseExecutor db, Uint8List id) async {
    final version = await currentVersion(db, id);
    if (version == null) return false;

    await db.delete(table, where: 'id = ?', whereArgs: [id]);
    await outbox.recordDelete(db, entityType, id, baseVersion: version);
    return true;
  }

  Future<int?> currentVersion(DatabaseExecutor db, Uint8List id) async {
    final rows = await db.query(table, columns: ['version'], where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : rows.first['version'] as int;
  }

  Future<Map<String, Object?>> selectRow(DatabaseExecutor db, Uint8List id) async {
    final rows = await db.query(table, where: 'id = ?', whereArgs: [id]);
    return rows.first;
  }
}
