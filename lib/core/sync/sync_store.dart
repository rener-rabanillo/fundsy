import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:fundsy/core/database/app_database.dart';
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/core/sync/sync_outbox.dart';
import 'package:fundsy/core/sync/sync_remote_datasource.dart';

/// What applying one pull did.
final class PullReport {
  const PullReport({this.applied = 0, this.skipped = 0, this.entityTypes = const {}, this.preferences});

  /// Changes written to SQLite (or, for preferences, handed to the caller).
  final int applied;

  /// Changes SQLite refused (e.g. a UNIQUE clash with a row this device made
  /// offline). They stay on the server; the cursor moves past them.
  final int skipped;

  /// The entity types that changed, to refresh the screens showing them.
  final Set<String> entityTypes;

  /// The pulled `preferences` record, when it should replace the device's
  /// preferences (no local change is waiting to be uploaded).
  final Map<String, Object?>? preferences;

  bool get changed => applied > 0;
}

/// What resolving a batch's conflicts did.
final class ConflictReport {
  const ConflictReport({this.requeued = 0, this.serverWon = 0, this.entityTypes = const {}});

  /// This device's edit was newer: queued again on top of the server's version.
  final int requeued;

  /// The server's version was newer (or an edit beat this device's delete):
  /// written to SQLite and the local operation dropped.
  final int serverWon;

  /// The entity types whose local rows changed.
  final Set<String> entityTypes;
}

/// Pulled rows or a server record reference records this device deleted
/// (e.g. another device added a transaction to a category deleted here
/// offline). Nothing was written. [parents] are `(entity_type, id)` pairs.
class SyncMissingParentsException implements Exception {
  const SyncMissingParentsException(this.parents);

  final Set<(String, String)> parents;

  @override
  String toString() => 'SyncMissingParentsException(${parents.length})';
}

/// The SQLite side of syncing: the pull cursor, applying pulled changes and
/// resolving push conflicts (newest edit wins). Never writes `sync_outbox`
/// for rows that came from the server, except to queue a record again when
/// this device's edit wins.
///
/// Records use the push wire format: the SQLite row as JSON with UUID strings
/// for BLOB ids and 0/1 booleans; an `account` is the `accounts` row merged
/// with its subtype row.
class SyncStore {
  const SyncStore(this._appDatabase, {this._outbox = const SyncOutbox()});

  final AppDatabase _appDatabase;
  final SyncOutbox _outbox;

  static const String _cursorKey = 'pull_cursor';

  /// `sync_state` keys `refresh_<entity type>`: the next pull replaces that
  /// type's rows even when their version isn't newer (a live outbox row still
  /// wins), then the key is removed. A migration sets one, with the cursor
  /// removed, when rows this device pulled earlier lost columns it didn't
  /// have yet (version 6: a budget allocation's `ends_budget` and
  /// `amount_released`).
  static String refreshKey(String entityType) => 'refresh_$entityType';

  /// `OutboxQueue.claim`'s default: failed operations with this many attempts
  /// are never sent again, so they no longer hold back pulled changes.
  static const int maxAttempts = 10;

  static const Map<String, String> _tables = {
    'category': 'categories',
    'account': 'accounts',
    'budget_allocation': 'monthly_budget_allocations',
    'goal': 'goals',
    'scheduled_transaction': 'scheduled_transactions',
    'transaction': 'transactions',
    'transfer': 'transfers',
    'reminder': 'reminders',
    'profile': 'profile',
  };

  /// Deletes run after every upsert, dependants first, so a record whose
  /// dependants are deleted in the same pull isn't seen as still in use.
  static const List<String> _deleteOrder = [
    'transfer',
    'transaction',
    'reminder',
    'budget_allocation',
    'scheduled_transaction',
    'goal',
    'account',
    'category',
  ];

  static String _detailTable(String accountType) => switch (accountType) {
    'cash' || 'asset' => 'cash_accounts',
    'credit' => 'credit_accounts',
    'liability' => 'liability_accounts',
    'loan' => 'loan_accounts',
    _ => throw FormatException('Unknown account type: $accountType'),
  };

  Future<Database> get _database => _appDatabase.database;

  /// The last cursor whose changes are applied; 0 before the first pull.
  Future<int> cursor() async {
    final database = await _database;
    final rows = await database.query('sync_state', where: 'key = ?', whereArgs: [_cursorKey]);
    return rows.isEmpty ? 0 : rows.first['value'] as int;
  }

  /// Whether this device has applied a pull since its data was erased (or
  /// since [restartPull]): every pull stores a cursor, even an empty one.
  Future<bool> hasPulled() async {
    final database = await _database;
    final rows = await database.query('sync_state', columns: ['key'], where: 'key = ?', whereArgs: [_cursorKey]);
    return rows.isNotEmpty;
  }

  /// The next pull starts from 0 (everything), e.g. to restore records whose
  /// local delete was dropped.
  Future<void> restartPull() async {
    final database = await _database;
    await database.delete('sync_state', where: 'key = ?', whereArgs: [_cursorKey]);
  }

  /// Applies every page of one pull and stores [cursor], all in one
  /// transaction with deferred foreign keys (a child can come before its
  /// parent). Throws [SyncMissingParentsException] (nothing written) when a
  /// pulled row needs a record this device deleted.
  ///
  /// A change is skipped while the entity has a live outbox row (the local
  /// edit wins until its push is answered) or when it isn't newer than the
  /// local row (this device's own pushes coming back), unless its type is
  /// marked for a refresh ([refreshKey]); the marks are cleared with this
  /// pull.
  Future<PullReport> applyPull(List<SyncChange> changes, {required int cursor}) async {
    final database = await _database;
    return database.transaction((txn) async {
      await txn.execute('PRAGMA defer_foreign_keys = ON;');
      final writer = _Writer(txn);
      final refreshKeys = [
        for (final row in await txn.query('sync_state', columns: ['key'], where: "key LIKE 'refresh\\_%' ESCAPE '\\'"))
          row['key']! as String,
      ];
      final latest = <(String, String), SyncChange>{};
      for (final change in changes) {
        latest[(change.entityType, change.entityId)] = change;
      }
      final ordered = latest.values.toList()..sort((a, b) => a.seq.compareTo(b.seq));

      var applied = 0;
      var skipped = 0;
      final types = <String>{};
      Map<String, Object?>? preferences;
      final written = <(String, Map<String, Object?>)>[];

      Future<void> run(SyncChange change, Future<List<(String, Map<String, Object?>)>?> Function() body) async {
        await txn.execute('SAVEPOINT pull_change;');
        try {
          final rows = await body();
          await txn.execute('RELEASE pull_change;');
          if (rows == null) return;
          written.addAll(rows);
          applied++;
          types.add(change.entityType);
        } on DatabaseException catch (error) {
          await txn.execute('ROLLBACK TO pull_change;');
          await txn.execute('RELEASE pull_change;');
          skipped++;
          if (kDebugMode) debugPrint('Pull skipped ${change.entityType} ${change.entityId}: $error');
        }
      }

      for (final change in ordered.where((change) => !change.isDelete)) {
        final record = change.record;
        if (record == null) continue;
        if (change.entityType == 'preferences') {
          if (!await writer.hasLiveOperation('preferences', DbCodecs.encodeId(change.entityId))) {
            preferences = record;
            applied++;
            types.add('preferences');
          }
          continue;
        }
        if (!_tables.containsKey(change.entityType)) continue;
        await run(change, () async {
          final id = DbCodecs.encodeId(change.entityId);
          if (await writer.hasLiveOperation(change.entityType, id)) return null;
          final local = await writer.version(change.entityType, id);
          if (local != null && change.version <= local && !refreshKeys.contains(refreshKey(change.entityType))) {
            return null;
          }
          if (change.entityType == 'profile' && local == null && await writer.hasProfile()) return null;
          return writer.upsert(change.entityType, id, record);
        });
      }

      final deletes = ordered.where((change) => change.isDelete && _tables.containsKey(change.entityType)).toList()
        ..sort((a, b) => _deleteOrder.indexOf(a.entityType).compareTo(_deleteOrder.indexOf(b.entityType)));
      for (final change in deletes) {
        if (change.entityType == 'profile') continue;
        await run(change, () async {
          final id = DbCodecs.encodeId(change.entityId);
          if (await writer.hasLiveOperation(change.entityType, id)) return null;
          if (await writer.version(change.entityType, id) == null) return null;
          if (await writer.delete(change.entityType, id)) return const [];
          // Still referenced by rows this device made since: an edit beats a
          // delete, so the record goes back to the server.
          await writer.requeue(change.entityType, id, version: change.version + 1, outbox: _outbox);
          return const [];
        });
      }

      final missing = await writer.missingParents(written);
      if (missing.isNotEmpty) throw SyncMissingParentsException(missing);

      for (final key in refreshKeys) {
        await txn.delete('sync_state', where: 'key = ?', whereArgs: [key]);
      }
      await txn.insert('sync_state', {
        'key': _cursorKey,
        'value': cursor,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      return PullReport(applied: applied, skipped: skipped, entityTypes: types, preferences: preferences);
    });
  }

  /// Drops this device's unsent deletes of [parents], because another
  /// device's rows still use them (an edit beats a delete). Returns how many
  /// were dropped; the records come back with a pull from 0.
  Future<int> dropDeletes(Set<(String, String)> parents) async {
    final database = await _database;
    return database.transaction((txn) async {
      var dropped = 0;
      for (final (type, id) in parents) {
        dropped += await txn.delete(
          'sync_outbox',
          where: "entity_type = ? AND entity_id = ? AND operation_type = 'delete'",
          whereArgs: [type, DbCodecs.encodeId(id)],
        );
      }
      return dropped;
    });
  }

  /// Settles operations the server answered with `conflict` (still
  /// `processing` in the outbox), newest edit wins:
  /// - this device's insert/update is newer (by `updated_at`), or the server
  ///   deleted the entity: queued again on top of the server's version (an
  ///   insert when it was deleted);
  /// - otherwise (and always when this device deleted it and the server has
  ///   an edit): the server's record replaces the local row and the
  ///   operation is dropped.
  ///
  /// A local edit made while the push was in flight is newer still, so it
  /// takes the server's version as its base and goes next.
  Future<ConflictReport> resolveConflicts(List<(OutboxOperation, SyncResult)> conflicts) async {
    if (conflicts.isEmpty) return const ConflictReport();
    final database = await _database;
    return database.transaction((txn) async {
      await txn.execute('PRAGMA defer_foreign_keys = ON;');
      final writer = _Writer(txn);
      var requeued = 0;
      var serverWon = 0;
      final types = <String>{};
      final written = <(String, Map<String, Object?>)>[];

      for (final (operation, result) in conflicts) {
        final record = result.record;
        final serverVersion = result.version ?? 0;
        final type = operation.entityType;
        final newer = await txn.query(
          'sync_outbox',
          columns: ['operation_id', 'operation_type'],
          where: "entity_type = ? AND entity_id = ? AND operation_status = 'pending'",
          whereArgs: [type, operation.entityId],
        );
        final local = operation.payload == null ? null : jsonDecode(operation.payload!) as Map<String, Object?>;
        final localWins =
            newer.isNotEmpty ||
            (local != null && (record == null || _isNewer(local['updated_at'], record['updated_at'])));

        if (localWins) {
          if (newer.isNotEmpty) {
            await txn.delete('sync_outbox', where: 'operation_id = ?', whereArgs: [operation.operationId]);
          }
          final target = newer.isNotEmpty ? newer.first['operation_id'] : operation.operationId;
          final targetType = newer.isNotEmpty ? newer.first['operation_type'] as String : operation.operationType;
          await txn.update(
            'sync_outbox',
            {
              if (record == null && targetType == 'update') 'operation_type': 'insert',
              if (record != null && targetType == 'insert') 'operation_type': 'update',
              'base_version': record == null ? 0 : serverVersion,
              'operation_status': 'pending',
              'updated_at': DbCodecs.utcNow(),
            },
            where: 'operation_id = ?',
            whereArgs: [target],
          );
          requeued++;
          continue;
        }

        await txn.delete('sync_outbox', where: 'operation_id = ?', whereArgs: [operation.operationId]);
        serverWon++;
        if (record == null || !_tables.containsKey(type)) continue;
        written.addAll(await writer.upsert(type, operation.entityId, record));
        types.add(type);
      }

      final missing = await writer.missingParents(written);
      if (missing.isNotEmpty) throw SyncMissingParentsException(missing);
      return ConflictReport(requeued: requeued, serverWon: serverWon, entityTypes: types);
    });
  }

  /// Whether the local `updated_at` is later than the server's. A missing or
  /// unreadable value loses.
  static bool _isNewer(Object? local, Object? server) {
    final localTime = local is String ? DateTime.tryParse(local) : null;
    final serverTime = server is String ? DateTime.tryParse(server) : null;
    if (localTime == null) return false;
    if (serverTime == null) return true;
    return localTime.isAfter(serverTime);
  }
}

/// Row writes inside one transaction, with the tables' column lists cached.
class _Writer {
  _Writer(this._txn);

  final Transaction _txn;
  final Map<String, Map<String, String>> _columns = {};
  final Map<String, List<List<Map<String, Object?>>>> _foreignKeys = {};
  final Map<String, List<(String, String)>> _restricting = {};

  /// Column name → declared type.
  Future<Map<String, String>> _columnsOf(String table) async => _columns[table] ??= {
    for (final row in await _txn.rawQuery('PRAGMA table_info($table);'))
      row['name'] as String: (row['type'] as String).toUpperCase(),
  };

  /// One list of `(from, to, table)` rows per foreign key of [table].
  Future<List<List<Map<String, Object?>>>> _foreignKeysOf(String table) async {
    final cached = _foreignKeys[table];
    if (cached != null) return cached;
    final byId = <int, List<Map<String, Object?>>>{};
    for (final row in await _txn.rawQuery('PRAGMA foreign_key_list($table);')) {
      (byId[row['id'] as int] ??= []).add(row);
    }
    return _foreignKeys[table] = byId.values.toList();
  }

  /// [record] as a row of [table]: known columns only, UUID strings as BLOBs,
  /// booleans as 0/1.
  Future<Map<String, Object?>> _row(String table, Map<String, Object?> record) async {
    final columns = await _columnsOf(table);
    return {
      for (final MapEntry(key: name, value: type) in columns.entries)
        if (record.containsKey(name))
          name: switch (record[name]) {
            final String text when type == 'BLOB' => DbCodecs.encodeId(text),
            final bool flag => flag ? 1 : 0,
            final value => value,
          },
    };
  }

  /// A live (unsent or unanswered) outbox row for the entity. Failed rows out
  /// of attempts are dead: they are removed so the server's state applies.
  Future<bool> hasLiveOperation(String entityType, Uint8List id) async {
    final rows = await _txn.query(
      'sync_outbox',
      columns: ['operation_status', 'attempts'],
      where: 'entity_type = ? AND entity_id = ?',
      whereArgs: [entityType, id],
    );
    if (rows.isEmpty) return false;
    final live = rows.any(
      (row) => row['operation_status'] != 'failed' || (row['attempts'] as int) < SyncStore.maxAttempts,
    );
    if (!live) {
      await _txn.delete('sync_outbox', where: 'entity_type = ? AND entity_id = ?', whereArgs: [entityType, id]);
    }
    return live;
  }

  Future<int?> version(String entityType, Uint8List id) async {
    final rows = await _txn.query(
      SyncStore._tables[entityType]!,
      columns: ['version'],
      where: 'id = ?',
      whereArgs: [id],
    );
    return rows.isEmpty ? null : rows.first['version'] as int;
  }

  Future<bool> hasProfile() async => (await _txn.query('profile', columns: ['id'], limit: 1)).isNotEmpty;

  /// UPDATE, then INSERT when no row was updated (never INSERT OR REPLACE,
  /// whose delete would cascade to children). Returns the rows written, as
  /// `(table, row)`, for the foreign-key check.
  Future<List<(String, Map<String, Object?>)>> upsert(
    String entityType,
    Uint8List id,
    Map<String, Object?> record,
  ) async {
    if (entityType == 'account') return _upsertAccount(id, record);
    final table = SyncStore._tables[entityType]!;
    final row = {...await _row(table, record), 'id': id};
    await _updateOrInsert(table, row, 'id', id);
    return [(table, row)];
  }

  Future<List<(String, Map<String, Object?>)>> _upsertAccount(Uint8List id, Map<String, Object?> record) async {
    final type = record['type'] as String;
    final detailTable = SyncStore._detailTable(type);
    final current = await _txn.query('accounts', columns: ['type'], where: 'id = ?', whereArgs: [id]);
    if (current.isNotEmpty) {
      final oldTable = SyncStore._detailTable(current.first['type'] as String);
      // Another subtype table: the old details go first, or the type change
      // cascading into them would break their CHECK.
      if (oldTable != detailTable) await _txn.delete(oldTable, where: 'account_id = ?', whereArgs: [id]);
    }
    final account = {...await _row('accounts', record), 'id': id};
    await _updateOrInsert('accounts', account, 'id', id);
    final detail = {
      ...await _row(detailTable, record)
        ..remove('account_id')
        ..remove('account_type'),
      'account_id': id,
      'account_type': type,
    };
    await _updateOrInsert(detailTable, detail, 'account_id', id);
    return [('accounts', account), (detailTable, detail)];
  }

  Future<void> _updateOrInsert(String table, Map<String, Object?> row, String key, Uint8List id) async {
    final values = Map.of(row)..remove(key);
    final updated = values.isEmpty ? 0 : await _txn.update(table, values, where: '$key = ?', whereArgs: [id]);
    if (updated == 0) await _txn.insert(table, row, conflictAlgorithm: ConflictAlgorithm.abort);
  }

  /// Deletes the entity's row (an account's subtype row and reminders go
  /// with it, as when the user deletes it). Returns false, with nothing
  /// deleted, when local rows still reference it through a `RESTRICT` key.
  /// That is checked here: with deferred foreign keys, SQLite would only
  /// refuse it at commit, failing the whole pull.
  Future<bool> delete(String entityType, Uint8List id) async {
    final table = SyncStore._tables[entityType]!;
    for (final (child, column) in await _restrictingKeys(table)) {
      final found = await _txn.query(child, columns: ['1'], where: '$column = ?', whereArgs: [id], limit: 1);
      if (found.isNotEmpty) return false;
    }
    await _txn.delete(table, where: 'id = ?', whereArgs: [id]);
    return true;
  }

  /// `(child table, column)` of every `ON DELETE RESTRICT` (or NO ACTION)
  /// key that points at [table]'s `id`.
  Future<List<(String, String)>> _restrictingKeys(String table) async {
    final cached = _restricting[table];
    if (cached != null) return cached;
    final tables = await _txn.query('sqlite_master', columns: ['name'], where: "type = 'table'");
    final keys = <(String, String)>[];
    for (final row in tables) {
      final child = row['name'] as String;
      for (final key in await _foreignKeysOf(child)) {
        final toId = key.where((column) => column['table'] == table && column['to'] == 'id');
        final action = (key.first['on_delete'] as String?)?.toUpperCase();
        if (toId.isEmpty || (action != 'RESTRICT' && action != 'NO ACTION')) continue;
        keys.add((child, toId.first['from'] as String));
      }
    }
    return _restricting[table] = keys;
  }

  /// Queues the local row as an insert at [version] (the server deleted it,
  /// but rows made here still use it).
  Future<void> requeue(String entityType, Uint8List id, {required int version, required SyncOutbox outbox}) async {
    final table = SyncStore._tables[entityType]!;
    await _txn.update(table, {'version': version}, where: 'id = ?', whereArgs: [id]);
    final row = (await _txn.query(table, where: 'id = ?', whereArgs: [id])).first;
    final payload = {...row};
    if (entityType == 'account') {
      final detail = await _txn.query(
        SyncStore._detailTable(row['type'] as String),
        where: 'account_id = ?',
        whereArgs: [id],
      );
      for (final entry in detail.first.entries) {
        if (entry.key != 'account_id' && entry.key != 'account_type') payload[entry.key] = entry.value;
      }
    }
    await outbox.recordInsert(
      _txn,
      SyncEntityType.values.firstWhere((type) => type.dbValue == entityType),
      id,
      payload,
    );
  }

  /// The `(entity_type, id)` of every record the [written] rows reference
  /// but that doesn't exist locally.
  Future<Set<(String, String)>> missingParents(List<(String, Map<String, Object?>)> written) async {
    final entityOf = {for (final MapEntry(:key, :value) in SyncStore._tables.entries) value: key};
    final missing = <(String, String)>{};
    for (final (table, row) in written) {
      for (final key in await _foreignKeysOf(table)) {
        final values = [for (final column in key) row[column['from']]];
        if (values.contains(null)) continue;
        final parent = key.first['table'] as String;
        final where = [for (final column in key) '${column['to']} = ?'].join(' AND ');
        final found = await _txn.query(parent, columns: ['1'], where: where, whereArgs: values, limit: 1);
        if (found.isNotEmpty) continue;
        final parentId = row[key.firstWhere((column) => column['to'] == 'id')['from']];
        final parentType = entityOf[parent];
        if (parentType != null && parentId is Uint8List) missing.add((parentType, DbCodecs.decodeId(parentId)));
      }
    }
    return missing;
  }
}
