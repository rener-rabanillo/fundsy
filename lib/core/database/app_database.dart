import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'database_migrations.dart';
import 'database_schema.dart';

class AppDatabase {
  /// `databaseFactory` and `path` are injectable so tests can use an in-memory
  /// database (e.g. `databaseFactoryFfi` + `inMemoryDatabasePath`).
  AppDatabase({this._databaseFactory, this._path});

  static final AppDatabase instance = AppDatabase();

  static const String _databaseName = 'fundsy.db';

  /// Bump with a step in [DatabaseMigrations] whenever the schema changes.
  static const int _databaseVersion = DatabaseMigrations.latestVersion;

  final DatabaseFactory? _databaseFactory;
  final String? _path;
  Future<Database>? _opening;

  /// Opens the database once and shares it. A failed open isn't kept: the
  /// next call tries again (e.g. after the user taps Retry).
  Future<Database> get database => _opening ??= _openOnce();

  Future<Database> _openOnce() async {
    try {
      return await _open();
    } catch (_) {
      _opening = null;
      rethrow;
    }
  }

  Future<Database> _open() async {
    final factory = _databaseFactory ?? databaseFactory;
    final path = _path ?? join(await factory.getDatabasesPath(), _databaseName);

    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: _databaseVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON;');
        },
        onCreate: (db, version) async {
          final batch = db.batch();
          for (final statement in DatabaseSchema.statements) {
            batch.execute(statement);
          }
          await batch.commit(noResult: true);
        },
        onUpgrade: DatabaseMigrations.upgrade,
      ),
    );
  }

  /// Closes the database and deletes its file (deleting the user's account).
  /// The next use creates an empty database.
  Future<void> deleteAll() async {
    final factory = _databaseFactory ?? databaseFactory;
    final path = _path ?? join(await factory.getDatabasesPath(), _databaseName);
    await close();
    await factory.deleteDatabase(path);
  }

  Future<void> close() async {
    final opening = _opening;
    _opening = null;
    if (opening != null) await (await opening).close();
  }
}
