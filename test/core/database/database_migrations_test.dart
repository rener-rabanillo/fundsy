import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/database/app_database.dart';
import 'package:fundsy/core/database/database_migrations.dart';
import 'package:fundsy/core/database/database_schema.dart';
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/core/domain/id_generator.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  late Directory directory;
  late String path;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('fundsy_migration_');
    path = join(directory.path, 'fundsy.db');
  });
  tearDown(() => directory.delete(recursive: true));

  /// The latest schema without version 3's `transactions.import_fingerprint`.
  List<String> version2Statements() => [
    for (final statement in DatabaseSchema.statements)
      if (statement != DatabaseSchema.transactionsImportFingerprintIndex)
        statement.replaceAll('${DatabaseSchema.transactionsImportFingerprintColumn},', ''),
  ];

  /// The version 1 schema: no `profile` table, and an outbox that rejects the
  /// `profile` and `preferences` entity types.
  Future<void> createVersion1() async {
    final db = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          for (final statement in version2Statements()) {
            if (statement == DatabaseSchema.profileTable) continue;
            await db.execute(statement.replaceAll(", 'profile', 'preferences')", ')'));
          }
        },
      ),
    );
    await db.insert('sync_outbox', {
      'operation_id': DbCodecs.encodeId(IdGenerator.newId()),
      'operation_type': 'insert',
      'entity_type': 'goal',
      'entity_id': DbCodecs.encodeId(IdGenerator.newId()),
      'payload': '{}',
    });
    await expectLater(
      db.insert('sync_outbox', {
        'operation_id': DbCodecs.encodeId(IdGenerator.newId()),
        'operation_type': 'update',
        'entity_type': 'profile',
        'entity_id': DbCodecs.encodeId(IdGenerator.newId()),
        'payload': '{}',
      }),
      throwsA(isA<DatabaseException>()),
    );
    await db.close();
  }

  test('version 1 → 2 adds the profile table and keeps pending outbox rows', () async {
    await createVersion1();

    final appDatabase = AppDatabase(databaseFactory: databaseFactoryFfi, path: path);
    final db = await appDatabase.database;

    // `getVersion()` is a sqflite extension that only works on its own class,
    // not on the app's ObservedDatabase.
    expect((await db.rawQuery('PRAGMA user_version')).single.values.single, DatabaseMigrations.latestVersion);
    expect((await db.query('sync_outbox')).single['entity_type'], 'goal');
    await db.insert('profile', {'id': DbCodecs.encodeId(IdGenerator.newId()), 'name': 'Ana', 'email': 'a@b.c'});
    await db.insert('sync_outbox', {
      'operation_id': DbCodecs.encodeId(IdGenerator.newId()),
      'operation_type': 'update',
      'entity_type': 'preferences',
      'entity_id': DbCodecs.encodeId(IdGenerator.newId()),
      'payload': '{}',
    });
    final indexes = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'index' AND tbl_name = 'sync_outbox'",
    );
    expect(
      indexes.map((row) => row['name']),
      containsAll(['uq_sync_outbox_pending_entity', 'idx_sync_outbox_status_created_at']),
    );
    // Version 4: the pull cursor's table.
    await db.insert('sync_state', {'key': 'pull_cursor', 'value': 7});
    expect((await db.query('sync_state')).single['value'], 7);
    await appDatabase.close();
  });

  test('version 2 → 3 adds transactions.import_fingerprint like a fresh install', () async {
    final v2 = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (db, version) async {
          for (final statement in version2Statements()) {
            await db.execute(statement);
          }
        },
      ),
    );
    expect(
      (await v2.rawQuery('PRAGMA table_info(transactions)')).map((c) => c['name']),
      isNot(contains('import_fingerprint')),
    );
    await v2.close();

    final migrated = AppDatabase(databaseFactory: databaseFactoryFfi, path: path);
    final db = await migrated.database;
    final migratedColumns = (await db.rawQuery('PRAGMA table_info(transactions)')).map((c) => c['name']).toList();
    final indexes = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'index' AND tbl_name = 'transactions'",
    );
    await migrated.close();

    final fresh = AppDatabase(databaseFactory: databaseFactoryFfi, path: inMemoryDatabasePath);
    final freshColumns = (await (await fresh.database).rawQuery('PRAGMA table_info(transactions)'))
        .map((c) => c['name'])
        .toList();
    await fresh.close();

    expect(migratedColumns, freshColumns);
    expect(migratedColumns.last, 'import_fingerprint');
    expect(indexes.map((row) => row['name']), contains('uq_transactions_import_fingerprint'));
  });

  test('version 4 → 5 rebuilds the views so only cash accounts are on-budget', () async {
    String toVersion4(String statement) => statement
        .replaceAll("a.type = 'cash' THEN 1", "a.type IN ('cash', 'credit') THEN 1")
        .replaceAll("a.type = 'cash' AND c.type = 'expense'", "a.type IN ('cash', 'credit') AND c.type = 'expense'");
    final v4 = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 4,
        onCreate: (db, version) async {
          for (final statement in DatabaseSchema.statements) {
            await db.execute(toVersion4(statement));
          }
        },
      ),
    );
    final creditId = DbCodecs.encodeId(IdGenerator.newId());
    await v4.insert('accounts', {'id': creditId, 'type': 'credit', 'name': 'Visa', 'icon': 'ic_card', 'color': 0});
    expect((await v4.query('all_accounts')).single['is_on_budget'], 1);
    await v4.close();

    final migrated = AppDatabase(databaseFactory: databaseFactoryFfi, path: path);
    final db = await migrated.database;
    expect((await db.query('all_accounts')).single['is_on_budget'], 0);
    final views = await db.rawQuery("SELECT name, sql FROM sqlite_master WHERE type = 'view' ORDER BY name");
    await migrated.close();

    final fresh = AppDatabase(databaseFactory: databaseFactoryFfi, path: inMemoryDatabasePath);
    final freshViews = await (await fresh.database).rawQuery(
      "SELECT name, sql FROM sqlite_master WHERE type = 'view' ORDER BY name",
    );
    await fresh.close();
    expect(views, freshViews);
  });

  test('deleteAll removes every row', () async {
    final appDatabase = AppDatabase(databaseFactory: databaseFactoryFfi, path: path);
    final db = await appDatabase.database;
    await db.insert('profile', {'id': DbCodecs.encodeId(IdGenerator.newId()), 'name': 'Ana', 'email': 'a@b.c'});

    await appDatabase.deleteAll();

    expect(await (await appDatabase.database).query('profile'), isEmpty);
    await appDatabase.close();
  });
}
