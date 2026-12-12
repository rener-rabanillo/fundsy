import 'package:fundsy/core/network/network_status.dart';
import 'package:fundsy/core/sync/outbox_queue.dart';
import 'package:fundsy/core/sync/sync_remote_datasource.dart';
import 'package:fundsy/core/sync/sync_store.dart';

/// The result of one push (or one full sync).
enum SyncPushResult {
  /// Nothing was waiting (and, for a sync, nothing new on the server).
  upToDate,

  /// The device can't reach the internet; nothing was sent.
  offline,

  /// The server couldn't be reached, or there is no session; kept queued.
  unavailable,

  /// Operations were sent or changes downloaded; see the outbox for any that
  /// failed.
  pushed,
}

/// What one [SyncService.sync] did.
final class SyncReport {
  const SyncReport(this.status, {this.entityTypes = const {}, this.preferences});

  final SyncPushResult status;

  /// Entity types whose local rows changed (pulled or settled conflicts), so
  /// the screens showing them can reload.
  final Set<String> entityTypes;

  /// Pulled preferences to apply on the device (SharedPreferences).
  final Map<String, Object?>? preferences;

  bool get changedLocalData => entityTypes.isNotEmpty;
}

/// Syncs SQLite with the server (protocol: `../fundsy-api/.claude/rules/sync.md`):
/// pushes the outbox (`POST /sync/push`), settles conflicts (newest edit
/// wins, see [SyncStore.resolveConflicts]), then pulls every change since
/// the stored cursor (`GET /sync/changes`) and applies it in one SQLite
/// transaction ([SyncStore.applyPull]).
class SyncService {
  const SyncService(this._queue, this._network, this._remote, {this._store});

  final OutboxQueue _queue;
  final NetworkStatus _network;
  final SyncRemoteDatasource _remote;

  /// Null: push only, and conflicts count as failed attempts.
  final SyncStore? _store;

  static const int batchSize = 100;

  /// Upper bound on batches per push, so operations re-queued by conflict
  /// resolution can't keep a push going forever.
  static const int maxBatches = 50;

  Future<SyncPushResult> push() async => (await _push()).$1;

  /// Push, then pull.
  Future<SyncReport> sync() async {
    final (pushed, settled) = await _push();
    if (_store == null || pushed == SyncPushResult.offline || pushed == SyncPushResult.unavailable) {
      return SyncReport(pushed, entityTypes: settled);
    }
    if (pushed == SyncPushResult.upToDate && !await _network.hasInternet()) {
      return SyncReport(SyncPushResult.offline, entityTypes: settled);
    }
    try {
      final report = await pull();
      final types = {...settled, ...report.entityTypes};
      final changed = pushed == SyncPushResult.pushed || report.changed;
      return SyncReport(
        changed ? SyncPushResult.pushed : SyncPushResult.upToDate,
        entityTypes: types..remove('preferences'),
        preferences: report.preferences,
      );
    } on SyncUnavailableException {
      return SyncReport(pushed == SyncPushResult.pushed ? pushed : SyncPushResult.unavailable, entityTypes: settled);
    }
  }

  /// Downloads every page after the stored cursor, then applies them all.
  /// Starts again from 0 once when the server asks for it
  /// (`RESYNC_REQUIRED`) or when pulled rows need records this device
  /// deleted (those deletes are dropped first, so the records come back).
  Future<PullReport> pull() async {
    final store = _store!;
    var since = await store.cursor();
    var restarted = false;
    while (true) {
      try {
        final changes = <SyncChange>[];
        var cursor = since;
        while (true) {
          final page = await _remote.pull(since: cursor);
          changes.addAll(page.changes);
          cursor = page.cursor;
          if (!page.hasMore) break;
        }
        return await store.applyPull(changes, cursor: cursor);
      } on SyncResyncRequiredException {
        if (restarted || since == 0) rethrow;
      } on SyncMissingParentsException catch (error) {
        if (restarted || await store.dropDeletes(error.parents) == 0) rethrow;
      }
      restarted = true;
      since = 0;
    }
  }

  Future<(SyncPushResult, Set<String>)> _push() async {
    await _queue.releaseStale();
    if (await _queue.countPending() == 0) return (SyncPushResult.upToDate, <String>{});
    if (!await _network.hasInternet()) return (SyncPushResult.offline, <String>{});

    var sent = false;
    final settled = <String>{};
    for (var round = 0; round < maxBatches; round++) {
      final batch = await _queue.claim(limit: batchSize);
      if (batch.isEmpty) break;
      try {
        var results = await _remote.push(batch);
        if (_store == null) {
          results = [for (final result in results) result.outcome == SyncOutcome.conflict ? SyncResult.failed : result];
        }
        await _queue.complete(batch, results);
        sent = true;
        final conflicts = [
          for (var index = 0; index < batch.length && index < results.length; index++)
            if (results[index].outcome == SyncOutcome.conflict) (batch[index], results[index]),
        ];
        if (conflicts.isNotEmpty) {
          final report = await _settle(conflicts);
          // Released for the next sync, after a pull restores what they need.
          if (report == null) break;
          settled.addAll(report.entityTypes);
          // Re-queued operations go in the next batch.
          if (report.requeued > 0) continue;
        }
      } on SyncUnavailableException {
        await _queue.release(batch);
        return (sent ? SyncPushResult.pushed : SyncPushResult.unavailable, settled);
      } catch (error) {
        await _queue.complete(batch, const [], error: error.toString());
        return (SyncPushResult.pushed, settled);
      }
      // A short batch took everything that was waiting (failed operations
      // just claimed again would be retried at once).
      if (batch.length < batchSize) break;
    }
    return (sent ? SyncPushResult.pushed : SyncPushResult.upToDate, settled);
  }

  /// When a server record needs a record this device deleted, that delete is
  /// dropped and the conflicts go back to the queue: the next pull (from 0)
  /// restores the record, and the next push settles them.
  Future<ConflictReport?> _settle(List<(OutboxOperation, SyncResult)> conflicts) async {
    final store = _store!;
    try {
      return await store.resolveConflicts(conflicts);
    } on SyncMissingParentsException catch (error) {
      await store.dropDeletes(error.parents);
      await store.restartPull();
      await _queue.release([for (final (operation, _) in conflicts) operation]);
      return null;
    }
  }
}
