import 'dart:typed_data';

import 'package:fundsy/core/database/app_database.dart';
import 'package:fundsy/core/sync/sync_outbox.dart';

/// Queues the preferences for upload in the sync outbox, keyed by the profile
/// id. Later changes merge into the pending row, so only the latest
/// preferences are uploaded.
///
/// The server stores them as its `preferences` entity (last writer wins);
/// pulled preferences are applied by `AutomationPreferences.applyPulled`.
class PreferencesSyncDatasource {
  const PreferencesSyncDatasource(this._appDatabase, {this._outbox = const SyncOutbox()});

  final AppDatabase _appDatabase;
  final SyncOutbox _outbox;

  /// Does nothing before a profile exists (nobody to sync to).
  Future<void> queue(Map<String, Object?> payload) async {
    final database = await _appDatabase.database;
    await database.transaction((txn) async {
      final profile = await txn.query('profile', columns: ['id'], limit: 1);
      if (profile.isEmpty) return;
      await _outbox.recordUpdate(
        txn,
        SyncEntityType.preferences,
        profile.first['id'] as Uint8List,
        payload,
        baseVersion: 0,
      );
    });
  }
}
