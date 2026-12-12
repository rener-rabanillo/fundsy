import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';
import 'package:fundsy/core/database/app_database.dart';
import 'package:fundsy/core/sync/sync_outbox.dart';
import 'package:fundsy/features/profile/data/models/profile_model.dart';

/// The single `profile` row.
class ProfileLocalDatasource {
  ProfileLocalDatasource(this._appDatabase, {SyncOutbox outbox = const SyncOutbox()})
    : _profile = SyncedTable('profile', SyncEntityType.profile, outbox: outbox);

  final AppDatabase _appDatabase;
  final SyncedTable _profile;

  Future<Database> get _database => _appDatabase.database;

  Future<ProfileModel?> get() async {
    final rows = await (await _database).query('profile', limit: 1);
    return rows.isEmpty ? null : ProfileModel.fromMap(rows.first);
  }

  Future<void> insert(ProfileModel model) async {
    final database = await _database;
    await database.transaction((txn) => _profile.insert(txn, model.toMap()));
  }

  /// Makes [model] the only profile, as the server holds it, without queuing
  /// anything for upload (the server already has it). A previous profile's
  /// pending name change is dropped (the server's profile wins); pending
  /// preferences move to the new id, so they still reach the server.
  Future<void> replaceFromServer(ProfileModel model, {required int version}) async {
    final database = await _database;
    await database.transaction((txn) async {
      final previous = await txn.query('profile', columns: ['id']);
      await txn.delete('profile');
      await txn.insert('profile', {...model.toMap(), 'version': version});
      for (final row in previous) {
        if (_sameId(row['id'] as Uint8List, model.id)) continue;
        await txn.delete('sync_outbox', where: "entity_type = 'profile' AND entity_id = ?", whereArgs: [row['id']]);
        await txn.update(
          'sync_outbox',
          {'entity_id': model.id},
          where: "entity_type = 'preferences' AND entity_id = ?",
          whereArgs: [row['id']],
        );
      }
    });
  }

  /// Updates the email without queuing an upload (the app can't change it;
  /// it only mirrors the server's).
  Future<void> setEmail(Uint8List id, String email) async {
    final database = await _database;
    await database.update('profile', {'email': email}, where: 'id = ?', whereArgs: [id]);
  }

  /// Returns false when the row is gone.
  Future<bool> update(ProfileModel model) async {
    final database = await _database;
    return database.transaction((txn) => _profile.update(txn, model.id, model.toMap()));
  }

  static bool _sameId(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    for (var index = 0; index < a.length; index++) {
      if (a[index] != b[index]) return false;
    }
    return true;
  }
}
