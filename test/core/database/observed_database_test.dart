import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/database/observed_database.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/test_database.dart';

void main() {
  group('tablesWrittenBy', () {
    test('names the table of a write statement', () {
      expect(tablesWrittenBy('INSERT INTO goals (id) VALUES (?)'), {'goals'});
      expect(tablesWrittenBy('insert or replace into Goals VALUES (?)'), {'goals'});
      expect(tablesWrittenBy('REPLACE INTO goals VALUES (?)'), {'goals'});
      expect(tablesWrittenBy('  UPDATE sync_outbox SET attempts = 1'), {'sync_outbox'});
      expect(tablesWrittenBy('UPDATE OR IGNORE "accounts" SET name = ?'), {'accounts'});
      expect(tablesWrittenBy('DELETE FROM transactions WHERE id = ?'), {'transactions'});
    });

    test('statements that change no rows name nothing; unknown ones name every table', () {
      for (final sql in [
        'PRAGMA defer_foreign_keys = ON;',
        'SAVEPOINT a;',
        'RELEASE a;',
        'ROLLBACK TO a;',
        'SELECT 1',
      ]) {
        expect(tablesWrittenBy(sql), isEmpty, reason: sql);
      }
      expect(tablesWrittenBy('CREATE TABLE x (a)'), {allTables});
    });
  });

  group('AppDatabase.changes', () {
    late TestStore store;
    late List<Set<String>> changes;

    setUp(() {
      store = TestStore();
      changes = [];
      store.appDatabase.changes.listen(changes.add);
    });

    tearDown(() => store.close());

    Future<void> settle() => Future<void>.delayed(Duration.zero);

    test('a repository write reports its tables once, after the commit', () async {
      await store.categories.add(food());
      await settle();
      expect(changes, hasLength(1));
      expect(changes.single, containsAll(['categories', 'sync_outbox']));
    });

    test('edits and deletes are reported too', () async {
      await store.categories.add(food());
      await store.categories.update(
        const Category(
          id: foodId,
          type: CategoryType.expense,
          name: 'Dining',
          icon: 'ic_food',
          color: color,
          isHidden: false,
        ),
      );
      await store.categories.delete(food().id);
      await settle();
      expect(changes, hasLength(3));
      expect(changes, everyElement(contains('categories')));
    });

    test('reads report nothing', () async {
      await store.categories.add(food());
      await settle();
      changes.clear();
      await store.categories.getAll();
      await store.rows('categories');
      await (await store.db).readTransaction((txn) => txn.query('categories'));
      await settle();
      expect(changes, isEmpty);
    });

    test('a rolled-back transaction reports nothing', () async {
      final db = await store.db;
      await expectLater(
        db.transaction((txn) async {
          await txn.insert('sync_state', {'key': 'x', 'value': 1});
          throw StateError('roll back');
        }),
        throwsStateError,
      );
      await settle();
      expect(changes, isEmpty);
    });

    test('writes outside a transaction are reported', () async {
      final db = await store.db;
      await db.rawDelete('DELETE FROM goals');
      await db.delete('categories');
      await settle();
      expect(changes, [
        {'goals'},
        {'categories'},
      ]);
    });

    test('erasing the database reports every table', () async {
      await store.appDatabase.deleteAll();
      await settle();
      expect(changes, [
        {allTables},
      ]);
    });
  });
}
