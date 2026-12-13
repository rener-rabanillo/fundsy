import 'package:sqflite/sqflite.dart';

/// Every table, for a change whose tables can't be told (an unrecognized raw
/// statement, or the whole database erased).
const String allTables = '*';

/// The tables a write statement changes: `{table}` for INSERT / REPLACE /
/// UPDATE / DELETE on a plain table, nothing for statements that change no
/// rows (PRAGMA, SAVEPOINT, RELEASE, ROLLBACK TO, SELECT), [allTables] for
/// anything else.
Set<String> tablesWrittenBy(String sql) {
  final statement = sql.trimLeft();
  final write = _write.firstMatch(statement);
  if (write != null) return {write.group(1)!.toLowerCase()};
  if (_noRows.hasMatch(statement)) return const {};
  return const {allTables};
}

final _write = RegExp(
  r'^(?:INSERT(?:\s+OR\s+\w+)?\s+INTO|REPLACE\s+INTO|UPDATE(?:\s+OR\s+\w+)?|DELETE\s+FROM)\s+["`\[]?(\w+)',
  caseSensitive: false,
);

final _noRows = RegExp(r'^(?:PRAGMA|SAVEPOINT|RELEASE|ROLLBACK|SELECT|WITH)\b', caseSensitive: false);

/// A [Database] that reports which tables were written, once the write is
/// committed: right after a write outside a transaction, and after the
/// commit for writes inside one (nothing when it rolls back). Reads report
/// nothing. [AppDatabase.changes] carries the reports to the providers.
///
/// sqflite's `getVersion()` / `setVersion()` extensions don't work on it
/// (they cast to sqflite's own class): use `PRAGMA user_version`.
///
/// [batch] is passed through unobserved: the app writes no batches outside
/// `onCreate`. Report its tables yourself if that changes.
class ObservedDatabase implements Database {
  ObservedDatabase(this._inner, this._onChanged);

  final Database _inner;
  final void Function(Set<String> tables) _onChanged;

  void _report(Set<String> tables) {
    if (tables.isNotEmpty) _onChanged(tables);
  }

  Future<int> _written(Future<int> write, Set<String> tables) async {
    final result = await write;
    _report(tables);
    return result;
  }

  @override
  Database get database => this;

  @override
  String get path => _inner.path;

  @override
  bool get isOpen => _inner.isOpen;

  @override
  Future<void> close() => _inner.close();

  @override
  Future<T> transaction<T>(Future<T> Function(Transaction txn) action, {bool? exclusive}) async {
    final written = <String>{};
    final result = await _inner.transaction(
      (txn) => action(_ObservedTransaction(txn, this, written)),
      exclusive: exclusive,
    );
    _report(written);
    return result;
  }

  @override
  Future<T> readTransaction<T>(Future<T> Function(Transaction txn) action) =>
      _inner.readTransaction((txn) => action(_ObservedTransaction(txn, this, <String>{})));

  @override
  Future<void> execute(String sql, [List<Object?>? arguments]) async {
    await _inner.execute(sql, arguments);
    _report(tablesWrittenBy(sql));
  }

  @override
  Future<int> rawInsert(String sql, [List<Object?>? arguments]) =>
      _written(_inner.rawInsert(sql, arguments), tablesWrittenBy(sql));

  @override
  Future<int> insert(
    String table,
    Map<String, Object?> values, {
    String? nullColumnHack,
    ConflictAlgorithm? conflictAlgorithm,
  }) => _written(_inner.insert(table, values, nullColumnHack: nullColumnHack, conflictAlgorithm: conflictAlgorithm), {
    table.toLowerCase(),
  });

  @override
  Future<int> rawUpdate(String sql, [List<Object?>? arguments]) =>
      _written(_inner.rawUpdate(sql, arguments), tablesWrittenBy(sql));

  @override
  Future<int> update(
    String table,
    Map<String, Object?> values, {
    String? where,
    List<Object?>? whereArgs,
    ConflictAlgorithm? conflictAlgorithm,
  }) => _written(
    _inner.update(table, values, where: where, whereArgs: whereArgs, conflictAlgorithm: conflictAlgorithm),
    {table.toLowerCase()},
  );

  @override
  Future<int> rawDelete(String sql, [List<Object?>? arguments]) =>
      _written(_inner.rawDelete(sql, arguments), tablesWrittenBy(sql));

  @override
  Future<int> delete(String table, {String? where, List<Object?>? whereArgs}) =>
      _written(_inner.delete(table, where: where, whereArgs: whereArgs), {table.toLowerCase()});

  @override
  Future<List<Map<String, Object?>>> query(
    String table, {
    bool? distinct,
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? groupBy,
    String? having,
    String? orderBy,
    int? limit,
    int? offset,
  }) => _inner.query(
    table,
    distinct: distinct,
    columns: columns,
    where: where,
    whereArgs: whereArgs,
    groupBy: groupBy,
    having: having,
    orderBy: orderBy,
    limit: limit,
    offset: offset,
  );

  @override
  Future<List<Map<String, Object?>>> rawQuery(String sql, [List<Object?>? arguments]) =>
      _inner.rawQuery(sql, arguments);

  @override
  Future<QueryCursor> rawQueryCursor(String sql, List<Object?>? arguments, {int? bufferSize}) =>
      _inner.rawQueryCursor(sql, arguments, bufferSize: bufferSize);

  @override
  Future<QueryCursor> queryCursor(
    String table, {
    bool? distinct,
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? groupBy,
    String? having,
    String? orderBy,
    int? limit,
    int? offset,
    int? bufferSize,
  }) => _inner.queryCursor(
    table,
    distinct: distinct,
    columns: columns,
    where: where,
    whereArgs: whereArgs,
    groupBy: groupBy,
    having: having,
    orderBy: orderBy,
    limit: limit,
    offset: offset,
    bufferSize: bufferSize,
  );

  @override
  Batch batch() => _inner.batch();

  @override
  // ignore: deprecated_member_use
  Future<T> devInvokeMethod<T>(String method, [Object? arguments]) => _inner.devInvokeMethod(method, arguments);

  @override
  // ignore: deprecated_member_use
  Future<T> devInvokeSqlMethod<T>(String method, String sql, [List<Object?>? arguments]) =>
      // ignore: deprecated_member_use
      _inner.devInvokeSqlMethod(method, sql, arguments);
}

/// Collects the tables written inside one transaction; the database reports
/// them after the commit.
class _ObservedTransaction implements Transaction {
  _ObservedTransaction(this._inner, this.database, this._written);

  final Transaction _inner;
  final Set<String> _written;

  @override
  final Database database;

  Future<int> _write(Future<int> write, Set<String> tables) {
    _written.addAll(tables);
    return write;
  }

  @override
  Future<void> execute(String sql, [List<Object?>? arguments]) {
    _written.addAll(tablesWrittenBy(sql));
    return _inner.execute(sql, arguments);
  }

  @override
  Future<int> rawInsert(String sql, [List<Object?>? arguments]) =>
      _write(_inner.rawInsert(sql, arguments), tablesWrittenBy(sql));

  @override
  Future<int> insert(
    String table,
    Map<String, Object?> values, {
    String? nullColumnHack,
    ConflictAlgorithm? conflictAlgorithm,
  }) => _write(_inner.insert(table, values, nullColumnHack: nullColumnHack, conflictAlgorithm: conflictAlgorithm), {
    table.toLowerCase(),
  });

  @override
  Future<int> rawUpdate(String sql, [List<Object?>? arguments]) =>
      _write(_inner.rawUpdate(sql, arguments), tablesWrittenBy(sql));

  @override
  Future<int> update(
    String table,
    Map<String, Object?> values, {
    String? where,
    List<Object?>? whereArgs,
    ConflictAlgorithm? conflictAlgorithm,
  }) => _write(_inner.update(table, values, where: where, whereArgs: whereArgs, conflictAlgorithm: conflictAlgorithm), {
    table.toLowerCase(),
  });

  @override
  Future<int> rawDelete(String sql, [List<Object?>? arguments]) =>
      _write(_inner.rawDelete(sql, arguments), tablesWrittenBy(sql));

  @override
  Future<int> delete(String table, {String? where, List<Object?>? whereArgs}) =>
      _write(_inner.delete(table, where: where, whereArgs: whereArgs), {table.toLowerCase()});

  @override
  Future<List<Map<String, Object?>>> query(
    String table, {
    bool? distinct,
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? groupBy,
    String? having,
    String? orderBy,
    int? limit,
    int? offset,
  }) => _inner.query(
    table,
    distinct: distinct,
    columns: columns,
    where: where,
    whereArgs: whereArgs,
    groupBy: groupBy,
    having: having,
    orderBy: orderBy,
    limit: limit,
    offset: offset,
  );

  @override
  Future<List<Map<String, Object?>>> rawQuery(String sql, [List<Object?>? arguments]) =>
      _inner.rawQuery(sql, arguments);

  @override
  Future<QueryCursor> rawQueryCursor(String sql, List<Object?>? arguments, {int? bufferSize}) =>
      _inner.rawQueryCursor(sql, arguments, bufferSize: bufferSize);

  @override
  Future<QueryCursor> queryCursor(
    String table, {
    bool? distinct,
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? groupBy,
    String? having,
    String? orderBy,
    int? limit,
    int? offset,
    int? bufferSize,
  }) => _inner.queryCursor(
    table,
    distinct: distinct,
    columns: columns,
    where: where,
    whereArgs: whereArgs,
    groupBy: groupBy,
    having: having,
    orderBy: orderBy,
    limit: limit,
    offset: offset,
    bufferSize: bufferSize,
  );

  @override
  Batch batch() => _inner.batch();
}
