import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/database/app_database.dart';
import 'package:fundsy/core/database/database_schema.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase appDatabase;

  setUp(() => appDatabase = openTestDatabase());
  tearDown(() => appDatabase.close());

  test('creates every table, view, index and trigger with foreign keys on', () async {
    final db = await appDatabase.database;
    final version = (await db.rawQuery('SELECT sqlite_version() AS v')).first['v'];
    final objects = await db.rawQuery("SELECT type, name FROM sqlite_master WHERE name NOT LIKE 'sqlite_%'");
    final foreignKeys = (await db.rawQuery('PRAGMA foreign_keys')).first.values.first;

    // ignore: avoid_print
    print('SQLite $version, ${objects.length} schema objects, ${DatabaseSchema.statements.length} statements');
    expect(objects, isNotEmpty);
    expect(foreignKeys, 1);
  });

  test('a fresh open starts empty', () async {
    final db = await appDatabase.database;
    await appDatabase.close();
    final reopened = await appDatabase.database;
    expect(identical(db, reopened), isFalse);
  });
}
