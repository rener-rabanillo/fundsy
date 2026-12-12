import 'dart:convert';
import 'dart:typed_data';

import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/core/network/api_client.dart';
import 'package:fundsy/core/network/api_exception.dart';

/// One pending local change, read from `sync_outbox`.
final class OutboxOperation {
  const OutboxOperation({
    required this.operationId,
    required this.operationType,
    required this.entityType,
    required this.entityId,
    required this.payload,
    required this.baseVersion,
    required this.attempts,
  });

  final Uint8List operationId;

  /// `insert`, `update` or `delete`.
  final String operationType;
  final String entityType;
  final Uint8List entityId;

  /// The row as JSON (UUID strings for ids); null for deletes.
  final String? payload;
  final int baseVersion;
  final int attempts;
}

/// What the server did with one operation.
enum SyncOutcome {
  /// Applied (or already applied: automated rows with the same deterministic
  /// ID count as accepted). The outbox row is removed.
  accepted,

  /// The server has a newer version. Kept as `conflict` for resolution.
  conflict,

  /// Rejected or not processed. Retried later.
  failed,
}

/// Thrown when there is no server to sync with (yet), or it can't be reached.
/// Nothing is counted as an attempt.
class SyncUnavailableException implements Exception {
  const SyncUnavailableException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The server's answer to one pushed operation.
final class SyncResult {
  const SyncResult(this.outcome, {this.version, this.record});

  static const SyncResult accepted = SyncResult(SyncOutcome.accepted);
  static const SyncResult failed = SyncResult(SyncOutcome.failed);

  final SyncOutcome outcome;

  /// The entity's version on the server now (null when unknown, or for a
  /// delete of something the server never had).
  final int? version;

  /// For a conflict: the server's current record (same wire format as a
  /// pulled record), or null when the entity was deleted on another device.
  final Map<String, Object?>? record;
}

/// Talks to the backend's sync API.
abstract interface class SyncRemoteDatasource {
  /// Returns one result per operation, in the same order.
  Future<List<SyncResult>> push(List<OutboxOperation> operations);

  /// One page of the changes after [since] (0 = everything). Throws
  /// [SyncResyncRequiredException] when [since] is ahead of the server.
  Future<SyncChangesPage> pull({required int since, int limit = 500});
}

/// For tests and builds without a server: every call is "unavailable", so
/// changes stay queued in the outbox.
class UnconfiguredSyncRemoteDatasource implements SyncRemoteDatasource {
  const UnconfiguredSyncRemoteDatasource();

  @override
  Future<List<SyncResult>> push(List<OutboxOperation> operations) async {
    throw const SyncUnavailableException('No sync server is configured.');
  }

  @override
  Future<SyncChangesPage> pull({required int since, int limit = 500}) async {
    throw const SyncUnavailableException('No sync server is configured.');
  }
}

/// One change from `GET /sync/changes`: the entity's latest state, in the
/// same wire format as the push payload (the SQLite row as JSON, UUID strings
/// for ids). [record] is null for a delete.
final class SyncChange {
  const SyncChange({
    required this.seq,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.version,
    required this.record,
  });

  final int seq;
  final String entityType;
  final String entityId;

  /// `upsert` or `delete`.
  final String operation;
  final int version;
  final Map<String, Object?>? record;

  bool get isDelete => operation == 'delete';

  factory SyncChange.fromJson(Map<String, Object?> json) => SyncChange(
    seq: json['seq'] as int,
    entityType: json['entity_type'] as String,
    entityId: json['entity_id'] as String,
    operation: json['operation'] as String,
    version: json['version'] as int,
    record: json['record'] as Map<String, Object?>?,
  );
}

/// One page of a pull. Store [cursor] (with the applied changes) and pull
/// again while [hasMore].
final class SyncChangesPage {
  const SyncChangesPage({required this.changes, required this.cursor, required this.hasMore});

  final List<SyncChange> changes;
  final int cursor;
  final bool hasMore;
}

/// The cursor is ahead of the server (e.g. restored from a backup): pull
/// everything again from 0.
class SyncResyncRequiredException implements Exception {
  const SyncResyncRequiredException();

  @override
  String toString() => 'SyncResyncRequiredException';
}

/// The Fundsy server's sync API (`POST /sync/push`, `GET /sync/changes`).
///
/// A missing session, a refused session, a 5xx or no answer at all is
/// [SyncUnavailableException]: the batch stays queued without counting an
/// attempt, and `operation_id` makes the retry safe. A refused request (4xx)
/// is thrown as [ApiException], so the batch counts as failed.
class ApiSyncRemoteDatasource implements SyncRemoteDatasource {
  const ApiSyncRemoteDatasource(this._client);

  final ApiClient _client;

  static const Map<String, SyncOutcome> _outcomes = {
    'accepted': SyncOutcome.accepted,
    'conflict': SyncOutcome.conflict,
    'failed': SyncOutcome.failed,
  };

  @override
  Future<List<SyncResult>> push(List<OutboxOperation> operations) async {
    if (operations.isEmpty) return const [];
    final data = await _call(
      () => _client.post(
        '/sync/push',
        body: {
          'operations': [
            for (final operation in operations)
              {
                'operation_id': DbCodecs.decodeId(operation.operationId),
                'operation_type': operation.operationType,
                'entity_type': operation.entityType,
                'entity_id': DbCodecs.decodeId(operation.entityId),
                'base_version': operation.baseVersion,
                'payload': switch (operation.payload) {
                  final String payload => jsonDecode(payload),
                  null => null,
                },
              },
          ],
        },
      ),
    );
    final results = data['results'];
    // One result per operation, in request order: anything else can't be
    // matched safely, so nothing is marked as applied.
    if (results is! List || results.length != operations.length) {
      throw const ApiException(code: ApiException.badResponse, message: 'Push results don’t match the batch.');
    }
    return [
      for (final result in results.cast<Map<String, Object?>>())
        SyncResult(
          _outcomes[result['outcome']] ?? SyncOutcome.failed,
          version: result['version'] as int?,
          record: result['record'] as Map<String, Object?>?,
        ),
    ];
  }

  @override
  Future<SyncChangesPage> pull({required int since, int limit = 500}) async {
    try {
      final data = await _call(() => _client.get('/sync/changes', query: {'since': since, 'limit': limit}));
      return SyncChangesPage(
        changes: [for (final change in data['changes'] as List) SyncChange.fromJson(change as Map<String, Object?>)],
        cursor: data['cursor'] as int,
        hasMore: data['has_more'] as bool,
      );
    } on ApiException catch (error) {
      if (error.code == 'RESYNC_REQUIRED') throw const SyncResyncRequiredException();
      rethrow;
    }
  }

  static Future<Map<String, Object?>> _call(Future<Map<String, Object?>> Function() request) async {
    try {
      return await request();
    } on ApiException catch (error) {
      if (error.isServerUnavailable || error.statusCode == 401) {
        throw SyncUnavailableException('Sync isn’t possible right now (${error.code}).');
      }
      rethrow;
    }
  }
}
