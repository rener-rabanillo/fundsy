import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';
import 'package:fundsy/core/database/app_database.dart';
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/core/sync/sync_outbox.dart';
import 'package:fundsy/features/categories/data/models/category_model.dart';

class CategoryLocalDatasource {
  CategoryLocalDatasource(this._appDatabase, {SyncOutbox outbox = const SyncOutbox()})
    : _categories = SyncedTable('categories', SyncEntityType.category, outbox: outbox),
      _allocations = SyncedTable('monthly_budget_allocations', SyncEntityType.budgetAllocation, outbox: outbox);

  final AppDatabase _appDatabase;
  final SyncedTable _categories;
  final SyncedTable _allocations;

  Future<Database> get _database => _appDatabase.database;

  Future<List<CategoryModel>> getAll() async {
    final database = await _database;
    final rows = await database.query('categories', orderBy: 'type ASC, name COLLATE NOCASE ASC');
    return rows.map(CategoryModel.fromMap).toList(growable: false);
  }

  Future<CategoryModel?> getById(Uint8List id) async {
    final database = await _database;
    final rows = await database.query('categories', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : CategoryModel.fromMap(rows.first);
  }

  Future<void> insert(CategoryModel model) async {
    final database = await _database;
    await database.transaction((txn) => _categories.insert(txn, model.toMap()));
  }

  /// When a default category was last edited, as far as sync is concerned:
  /// never. Every device creates the defaults with the same ids, so the server
  /// may already hold one the user edited on another phone. Newest edit wins
  /// a sync conflict, so a default stamped with the current time would undo
  /// that edit; stamped with the epoch, any real edit wins.
  static final String neverEdited = DbCodecs.encodeUtc(DateTime.utc(1970));

  /// The device-local `sync_state` key holding the version of the default
  /// category list this device has seeded.
  static const String defaultsVersionKey = 'default_categories_version';

  /// The default category list version this device has seeded, 0 if none.
  Future<int> defaultsVersion() async {
    final database = await _database;
    final rows = await database.query(
      'sync_state',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [defaultsVersionKey],
    );
    return rows.isEmpty ? 0 : rows.first['value'] as int;
  }

  /// Inserts each default category whose id isn't stored yet, in one
  /// transaction (an outbox row for each insert only), stamped [neverEdited].
  /// With [defaultsVersion], also records that this device seeded that list.
  Future<void> insertMissing(List<CategoryModel> models, {int? defaultsVersion}) async {
    final database = await _database;
    await database.transaction((txn) async {
      for (final model in models) {
        final found = await txn.query('categories', columns: ['id'], where: 'id = ?', whereArgs: [model.id], limit: 1);
        if (found.isEmpty) await _categories.insert(txn, {...model.toMap(), 'updated_at': neverEdited});
      }
      if (defaultsVersion != null) {
        await txn.insert('sync_state', {
          'key': defaultsVersionKey,
          'value': defaultsVersion,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  /// Gives each stored default category the icon and color in [models], as
  /// long as nobody has edited it (its `updated_at` is still [neverEdited]).
  /// The row keeps that stamp, so an edit made on another phone still wins a
  /// sync conflict; the version is bumped and the change queued for upload.
  Future<void> restyleUntouched(List<CategoryModel> models) async {
    final database = await _database;
    await database.transaction((txn) async {
      for (final model in models) {
        final rows = await txn.query(
          'categories',
          columns: ['version', 'updated_at', 'icon', 'color'],
          where: 'id = ?',
          whereArgs: [model.id],
        );
        if (rows.isEmpty) continue;
        final row = rows.first;
        if (row['updated_at'] != neverEdited) continue;
        if (row['icon'] == model.icon && row['color'] == model.color) continue;

        final version = row['version'] as int;
        await txn.update(
          'categories',
          {'icon': model.icon, 'color': model.color, 'version': version + 1},
          where: 'id = ?',
          whereArgs: [model.id],
        );
        await _categories.outbox.recordUpdate(
          txn,
          SyncEntityType.category,
          model.id,
          await _categories.selectRow(txn, model.id),
          baseVersion: version,
        );
      }
    });
  }

  /// Returns false when the category doesn't exist. Throws
  /// [RuleViolationException] when the type differs.
  Future<bool> update(CategoryModel model) async {
    final database = await _database;

    return database.transaction((txn) async {
      final rows = await txn.query('categories', columns: ['type'], where: 'id = ?', whereArgs: [model.id]);
      if (rows.isEmpty) return false;
      if (rows.first['type'] != model.type) {
        throw const RuleViolationException(
          'A category’s type can’t be changed.',
          code: AppErrorCode.categoryTypeLocked,
        );
      }
      return _categories.update(txn, model.id, model.toMap()..remove('type'));
    });
  }

  Future<bool> hide(Uint8List id, int value) async {
    final database = await _database;
    return database.transaction((txn) => _categories.update(txn, id, {'is_hidden': value}));
  }

  /// How many transactions use the category.
  Future<int> countTransactions(Uint8List id) async {
    final database = await _database;
    return Sqflite.firstIntValue(
      await database.rawQuery('SELECT COUNT(*) FROM transactions WHERE category_id = ?;', [id]),
    )!;
  }

  /// Hard delete. Blocked ([DependencyException]) while transactions,
  /// scheduled transactions or an account's earned-interest setting use the
  /// category: those keep their history, so the category is hidden instead.
  /// Its budget allocations are deleted with it, which returns their funding
  /// to the money bag.
  Future<bool> delete(Uint8List id) async {
    final database = await _database;

    return database.transaction((txn) async {
      final rows = await txn.query('categories', columns: ['id'], where: 'id = ?', whereArgs: [id]);
      if (rows.isEmpty) return false;

      await _ensureUnused(txn, id, 'transactions', 'category_id', 'transaction record', 'transactions');
      await _ensureUnused(
        txn,
        id,
        'scheduled_transactions',
        'category_id',
        'scheduled transaction',
        'scheduledTransactions',
      );
      await _ensureUnused(
        txn,
        id,
        'cash_accounts',
        'interest_category_id',
        'account’s earned interest setting',
        'earnedInterest',
      );

      final allocations = await txn.query(
        'monthly_budget_allocations',
        columns: ['id'],
        where: 'category_id = ?',
        whereArgs: [id],
      );
      for (final row in allocations) {
        await _allocations.delete(txn, row['id'] as Uint8List);
      }

      return _categories.delete(txn, id);
    });
  }

  /// [usage] names what uses the category in the error (`transactions`,
  /// `scheduledTransactions` or `earnedInterest`).
  Future<void> _ensureUnused(
    DatabaseExecutor db,
    Uint8List id,
    String table,
    String column,
    String noun,
    String usage,
  ) async {
    final count = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM $table WHERE $column = ?;', [id]))!;
    if (count > 0) {
      throw DependencyException(
        'Category is used in $count $noun${count > 1 ? 's' : ''}.',
        code: AppErrorCode.categoryInUse,
        args: {'count': count, 'usage': usage},
      );
    }
  }
}
