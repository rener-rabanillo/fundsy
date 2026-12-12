import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';
import 'package:fundsy/core/database/app_database.dart';
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/core/domain/automation_fingerprint.dart';
import 'package:fundsy/core/sync/sync_outbox.dart';
import 'package:fundsy/features/scheduled_transactions/data/models/scheduled_transaction_model.dart';

class ScheduledTransactionLocalDatasource {
  ScheduledTransactionLocalDatasource(this._appDatabase, {SyncOutbox outbox = const SyncOutbox()})
    : _schedules = SyncedTable('scheduled_transactions', SyncEntityType.scheduledTransaction, outbox: outbox),
      _transactions = SyncedTable('transactions', SyncEntityType.transaction, outbox: outbox),
      _transfers = SyncedTable('transfers', SyncEntityType.transfer, outbox: outbox),
      _reminders = SyncedTable('reminders', SyncEntityType.reminder, outbox: outbox);

  final AppDatabase _appDatabase;
  final SyncedTable _schedules;
  final SyncedTable _transactions;
  final SyncedTable _transfers;
  final SyncedTable _reminders;

  Future<Database> get _database => _appDatabase.database;

  Future<List<ScheduledTransactionModel>> getAll() async {
    final database = await _database;
    final rows = await database.query(
      'scheduled_transactions',
      orderBy: 'is_active DESC, next_occurrence_at IS NULL, next_occurrence_at ASC, id ASC',
    );
    return rows.map(ScheduledTransactionModel.fromMap).toList(growable: false);
  }

  Future<ScheduledTransactionModel?> getById(Uint8List id) async {
    final database = await _database;
    final rows = await database.query('scheduled_transactions', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : ScheduledTransactionModel.fromMap(rows.first);
  }

  /// [moment] is a local `YYYY-MM-DDTHH:MM:SS`.
  Future<List<ScheduledTransactionModel>> getDue(String moment) async {
    final database = await _database;
    final rows = await database.query(
      'scheduled_transactions',
      where: 'is_active = 1 AND next_occurrence_at IS NOT NULL AND next_occurrence_at <= ?',
      whereArgs: [moment],
      orderBy: 'next_occurrence_at ASC',
    );
    return rows.map(ScheduledTransactionModel.fromMap).toList(growable: false);
  }

  Future<void> insert(ScheduledTransactionModel model) async {
    final database = await _database;
    await database.transaction((txn) => _schedules.insert(txn, model.toMap()));
  }

  Future<bool> update(ScheduledTransactionModel model) async {
    final database = await _database;
    return database.transaction((txn) => _schedules.update(txn, model.id, model.toMap()));
  }

  /// Unlinks the schedule's posted transactions and deletes its reminder,
  /// both through the outbox, then deletes the schedule.
  Future<bool> delete(Uint8List id) async {
    final database = await _database;
    return database.transaction((txn) async {
      if (await _schedules.currentVersion(txn, id) == null) return false;

      final posted = await txn.query(
        'transactions',
        columns: ['id'],
        where: 'scheduled_transaction_id = ?',
        whereArgs: [id],
      );
      for (final row in posted) {
        await _transactions.update(txn, row['id'] as Uint8List, {'scheduled_transaction_id': null});
      }
      final reminders = await txn.query('reminders', columns: ['id'], where: 'entity_id = ?', whereArgs: [id]);
      for (final row in reminders) {
        await _reminders.delete(txn, row['id'] as Uint8List);
      }
      return _schedules.delete(txn, id);
    });
  }

  /// Posts the occurrence at [occurrence] from the stored schedule and moves
  /// it to [nextOccurrenceAt] (local date-time text), or finishes it when
  /// null. Nothing is posted when [post] is false, when the occurrence already
  /// exists (same fingerprint), or when one of its accounts is closed.
  /// Returns whether rows were posted; false too when the schedule is gone.
  Future<bool> postOccurrence(
    Uint8List scheduleId,
    DateTime occurrence, {
    String? nextOccurrenceAt,
    bool post = true,
  }) async {
    final database = await _database;
    return database.transaction((txn) async {
      final rows = await txn.query('scheduled_transactions', where: 'id = ?', whereArgs: [scheduleId]);
      if (rows.isEmpty) return false;
      final schedule = ScheduledTransactionModel.fromMap(rows.first);

      var posted = false;
      if (post && !await _anyAccountClosed(txn, schedule)) {
        posted = await _post(txn, schedule, occurrence);
      }
      await _schedules.update(txn, scheduleId, {
        'next_occurrence_at': nextOccurrenceAt,
        'is_active': nextOccurrenceAt == null ? 0 : 1,
      });
      return posted;
    });
  }

  Future<bool> _post(DatabaseExecutor txn, ScheduledTransactionModel schedule, DateTime occurrence) async {
    final scheduleId = DbCodecs.decodeId(schedule.id);
    final occurredAt = DbCodecs.encodeLocalDateTime(occurrence);
    Map<String, Object?> row(
      String fingerprint,
      Uint8List accountId,
      Uint8List? categoryId,
      String kind,
      bool credit,
    ) => {
      'id': DbCodecs.encodeId(AutomationFingerprint.idFor(fingerprint)),
      'account_id': accountId,
      'category_id': categoryId,
      'kind': kind,
      'occurred_at': occurredAt,
      'description': schedule.description,
      'debit': credit ? null : schedule.amount,
      'credit': credit ? schedule.amount : null,
      'note': schedule.note,
      'automation_type': 'scheduled_transaction',
      'automation_fingerprint': fingerprint,
      'scheduled_transaction_id': schedule.id,
    };

    switch (schedule.type) {
      case 'inflow' || 'outflow':
        final inflow = schedule.type == 'inflow';
        final fingerprint = AutomationFingerprint.scheduledTransaction(scheduleId, occurrence);
        if (await _exists(txn, fingerprint)) return false;
        final accountId = inflow ? schedule.destinationAccountId! : schedule.sourceAccountId!;
        await _transactions.insert(txn, row(fingerprint, accountId, schedule.categoryId, 'standard', inflow));
        return true;
      default:
        final sourceFingerprint = AutomationFingerprint.scheduledTransaction(scheduleId, occurrence, leg: 'source');
        final destinationFingerprint = AutomationFingerprint.scheduledTransaction(
          scheduleId,
          occurrence,
          leg: 'destination',
        );
        if (await _exists(txn, sourceFingerprint) || await _exists(txn, destinationFingerprint)) return false;

        // The category goes on the on-budget leg, and only when the transfer
        // crosses the budget boundary (the accounts may have changed since
        // the schedule was saved).
        final sourceOnBudget = await _isOnBudget(txn, schedule.sourceAccountId!);
        final destinationOnBudget = await _isOnBudget(txn, schedule.destinationAccountId!);
        final crosses = sourceOnBudget != destinationOnBudget;
        final category = crosses ? schedule.categoryId : null;

        final source = row(
          sourceFingerprint,
          schedule.sourceAccountId!,
          sourceOnBudget ? category : null,
          'transfer',
          false,
        );
        final destination = row(
          destinationFingerprint,
          schedule.destinationAccountId!,
          destinationOnBudget ? category : null,
          'transfer',
          true,
        );
        await _transactions.insert(txn, source);
        await _transactions.insert(txn, destination);
        final transferFingerprint = AutomationFingerprint.scheduledTransaction(scheduleId, occurrence, leg: 'transfer');
        await _transfers.insert(txn, {
          'id': DbCodecs.encodeId(AutomationFingerprint.idFor(transferFingerprint)),
          'source_transaction_id': source['id'],
          'destination_transaction_id': destination['id'],
        });
        return true;
    }
  }

  /// Equivalent to inserting with `ConflictAlgorithm.ignore` on the UNIQUE
  /// fingerprint, but lets the outbox record only rows that were inserted.
  Future<bool> _exists(DatabaseExecutor txn, String fingerprint) async {
    final rows = await txn.query(
      'transactions',
      columns: ['id'],
      where: 'automation_fingerprint = ?',
      whereArgs: [fingerprint],
    );
    return rows.isNotEmpty;
  }

  Future<bool> _anyAccountClosed(DatabaseExecutor txn, ScheduledTransactionModel schedule) async {
    for (final id in [schedule.sourceAccountId, schedule.destinationAccountId].nonNulls) {
      final rows = await txn.query('accounts', columns: ['is_closed'], where: 'id = ?', whereArgs: [id]);
      if (rows.isEmpty || rows.first['is_closed'] == 1) return true;
    }
    return false;
  }

  Future<bool> _isOnBudget(DatabaseExecutor txn, Uint8List accountId) async {
    final rows = await txn.query('accounts', columns: ['type'], where: 'id = ?', whereArgs: [accountId]);
    if (rows.isEmpty) throw StateError('Account not found');
    final type = rows.first['type'] as String;
    return type == 'cash' || type == 'credit';
  }
}
