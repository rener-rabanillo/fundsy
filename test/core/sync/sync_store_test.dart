import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/core/network/network_status.dart';
import 'package:fundsy/core/sync/outbox_queue.dart';
import 'package:fundsy/core/sync/sync_remote_datasource.dart';
import 'package:fundsy/core/sync/sync_service.dart';
import 'package:fundsy/core/sync/sync_store.dart';
import 'package:fundsy/features/categories/domain/default_categories.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/test_database.dart';

const _lunchId = '01936f4e-0000-7000-8000-0000000000c1';

Transaction _lunch() => Transaction(
  id: _lunchId,
  accountId: walletId,
  categoryId: foodId,
  occurredAt: DateTime(2026, 12, 12, 12),
  description: 'Lunch',
  side: EntrySide.debit,
  amount: php(25000),
);

/// The server's records: outbox payloads (the same wire format) captured
/// from rows written through the real repositories. In-memory test databases
/// share one connection, so the rows are then wiped from the device.
class _Server {
  _Server(this._records);

  final Map<(String, String), Map<String, Object?>> _records;
  var _seq = 0;

  static Future<_Server> capture(TestStore store) async {
    final records = {
      for (final row in await store.rows('sync_outbox'))
        (row['entity_type']! as String, DbCodecs.decodeId(row['entity_id'])):
            jsonDecode(row['payload']! as String) as Map<String, Object?>,
    };
    final db = await store.db;
    for (final table in ['transactions', 'cash_accounts', 'accounts', 'categories', 'sync_outbox']) {
      await db.delete(table);
    }
    return _Server(records);
  }

  Map<String, Object?> record(String entityType, String id) => {..._records[(entityType, id)]!};

  SyncChange upsert(String entityType, String id, {int? version, Map<String, Object?> changes = const {}}) {
    final changed = {...record(entityType, id), ...changes};
    if (version != null) changed['version'] = version;
    return SyncChange(
      seq: ++_seq,
      entityType: entityType,
      entityId: id,
      operation: 'upsert',
      version: changed['version']! as int,
      record: changed,
    );
  }

  SyncChange delete(String entityType, String id, {required int version}) => SyncChange(
    seq: ++_seq,
    entityType: entityType,
    entityId: id,
    operation: 'delete',
    version: version,
    record: null,
  );
}

class _Online implements NetworkStatus {
  @override
  Future<bool> hasInternet() async => true;

  @override
  Stream<bool> get onConnectionChange => const Stream.empty();
}

/// Serves [pages] in order; a `null` page answers RESYNC_REQUIRED.
class _PullRemote implements SyncRemoteDatasource {
  _PullRemote(this.pages);

  final List<SyncChangesPage?> pages;
  final asked = <int>[];

  @override
  Future<List<SyncResult>> push(List<OutboxOperation> operations) async => [
    for (final _ in operations) SyncResult.accepted,
  ];

  @override
  Future<SyncChangesPage> pull({required int since, int limit = 500}) async {
    asked.add(since);
    final page = pages.removeAt(0);
    if (page == null) throw const SyncResyncRequiredException();
    return page;
  }
}

void main() {
  late _Server server;
  late TestStore phone;
  late SyncStore sync;

  setUp(() async {
    phone = TestStore();
    await phone.categories.add(food());
    await phone.accounts.add(wallet());
    await phone.transactions.add(_lunch());
    server = await _Server.capture(phone);
    sync = SyncStore(phone.appDatabase);
  });

  tearDown(() => phone.close());

  List<SyncChange> everything() => [
    // The transaction before its parents: deferred foreign keys allow it.
    server.upsert('transaction', _lunchId),
    server.upsert('category', foodId),
    server.upsert('account', walletId),
  ];

  group('applyPull', () {
    test('writes pulled rows without outbox rows and stores the cursor', () async {
      final report = await sync.applyPull(everything(), cursor: 42);

      expect(report.applied, 3);
      expect(report.entityTypes, {'transaction', 'category', 'account'});
      expect(await phone.count('categories'), 1);
      expect(await phone.count('accounts'), 1);
      expect(await phone.count('cash_accounts'), 1);
      expect((await phone.transactions.getById(_lunchId))?.amount, php(25000));
      expect(await phone.count('sync_outbox'), 0);
      expect(await sync.cursor(), 42);
    });

    test('applies newer versions and skips ones this device already has', () async {
      await sync.applyPull(everything(), cursor: 3);

      await sync.applyPull([
        server.upsert('category', foodId, version: 3, changes: {'name': 'Dining'}),
      ], cursor: 4);
      expect((await phone.categories.getById(foodId))?.name, 'Dining');

      final report = await sync.applyPull([
        server.upsert('category', foodId, version: 3, changes: {'name': 'Stale'}),
      ], cursor: 5);
      expect(report.applied, 0);
      expect((await phone.categories.getById(foodId))?.name, 'Dining');
      expect(await sync.cursor(), 5);
    });

    test('a refresh mark replaces rows that aren’t newer, once, but not local edits waiting to upload', () async {
      await sync.applyPull(everything(), cursor: 3);
      // Salary was added here and waits to be uploaded.
      await phone.categories.add(salary());
      final db = await phone.db;
      await db.insert('sync_state', {'key': SyncStore.refreshKey('category'), 'value': 1});

      final version =
          (await phone.rows('categories', where: 'id = ?', whereArgs: [DbCodecs.encodeId(foodId)])).single['version']!
              as int;
      await sync.applyPull([
        server.upsert('category', foodId, version: version, changes: {'name': 'Dining'}),
        SyncChange(
          seq: 99,
          entityType: 'category',
          entityId: salaryId,
          operation: 'upsert',
          version: 9,
          record: {
            ...server.record('category', foodId),
            'id': salaryId,
            'type': 'income',
            'name': 'Wages',
            'version': 9,
          },
        ),
      ], cursor: 4);
      expect((await phone.categories.getById(foodId))?.name, 'Dining');
      expect((await phone.categories.getById(salaryId))?.name, salary().name);
      expect(await phone.count('sync_state', where: "key LIKE 'refresh%'"), 0);

      // The mark is gone: the same version is skipped again.
      await sync.applyPull([
        server.upsert('category', foodId, version: version, changes: {'name': 'Stale'}),
      ], cursor: 5);
      expect((await phone.categories.getById(foodId))?.name, 'Dining');
    });

    test('keeps a local edit that is waiting to be uploaded', () async {
      await sync.applyPull(everything(), cursor: 3);
      final local = await phone.categories.getById(foodId);
      await phone.categories.update(
        Category(
          id: foodId,
          type: CategoryType.expense,
          name: 'Meals',
          icon: local!.icon,
          color: local.color,
          isHidden: false,
        ),
      );

      await sync.applyPull([
        server.upsert('category', foodId, version: 9, changes: {'name': 'Dining'}),
      ], cursor: 4);
      expect((await phone.categories.getById(foodId))?.name, 'Meals');
    });

    test('moves an account to another subtype table when its type changes', () async {
      await sync.applyPull(everything(), cursor: 3);
      final change = server.upsert(
        'account',
        walletId,
        version: 5,
        changes: {'type': 'credit', 'credit_limit': 5000000, 'statement_day': 15, 'payment_grace_period': 21},
      );

      await sync.applyPull([change], cursor: 4);
      expect(await phone.count('cash_accounts'), 0);
      expect((await phone.rows('credit_accounts')).single['credit_limit'], 5000000);
      expect((await phone.rows('accounts')).single['type'], 'credit');
    });

    test('deletes, dependants first, and keeps records local rows still use', () async {
      await sync.applyPull(everything(), cursor: 3);
      await sync.applyPull([
        server.delete('category', foodId, version: 2),
        server.delete('transaction', _lunchId, version: 2),
      ], cursor: 4);
      expect(await phone.count('transactions'), 0);
      expect(await phone.count('categories'), 0);

      // A category deleted elsewhere while this device added a transaction to it.
      await sync.applyPull([server.upsert('category', foodId, version: 3)], cursor: 5);
      await phone.transactions.add(_lunch());
      await (await phone.db).delete('sync_outbox', where: 'entity_type = ?', whereArgs: ['category']);
      await sync.applyPull([server.delete('category', foodId, version: 4)], cursor: 6);

      expect(await phone.count('categories'), 1);
      expect(await phone.pendingOperation('category', foodId), 'insert');
      expect((await phone.rows('categories')).single['version'], 5);
    });

    test('refuses rows that need a record deleted here, and dropping that delete lets them in', () async {
      await sync.applyPull([server.upsert('category', foodId), server.upsert('account', walletId)], cursor: 2);
      await phone.categories.delete(foodId);

      await expectLater(
        sync.applyPull([server.upsert('transaction', _lunchId)], cursor: 3),
        throwsA(isA<SyncMissingParentsException>().having((error) => error.parents, 'parents', {('category', foodId)})),
      );
      expect(await phone.count('transactions'), 0);
      expect(await sync.cursor(), 2);

      expect(await sync.dropDeletes({('category', foodId)}), 1);
      await sync.applyPull(everything(), cursor: 3);
      expect(await phone.count('transactions'), 1);
    });

    test('hands over pulled preferences only when none are waiting to be uploaded', () async {
      const profileId = '01936f4e-0000-7000-8000-0000000000f1';
      final change = SyncChange(
        seq: 1,
        entityType: 'preferences',
        entityId: profileId,
        operation: 'upsert',
        version: 2,
        record: const {'theme': 'dark', 'language': 'fil', 'currency_code': 'USD', 'notifications_enabled': false},
      );
      expect((await sync.applyPull([change], cursor: 1)).preferences?['theme'], 'dark');

      await (await phone.db).insert('sync_outbox', {
        'operation_id': DbCodecs.encodeId('01936f4e-0000-7000-8000-0000000000f2'),
        'operation_type': 'update',
        'entity_type': 'preferences',
        'entity_id': DbCodecs.encodeId(profileId),
        'payload': '{}',
      });
      expect((await sync.applyPull([change], cursor: 2)).preferences, isNull);
    });
  });

  group('resolveConflicts (newest edit wins)', () {
    late OutboxQueue queue;

    setUp(() async {
      await sync.applyPull(everything(), cursor: 3);
      queue = OutboxQueue(phone.appDatabase);
    });

    Future<void> edit(String name) async {
      final local = await phone.categories.getById(foodId);
      await phone.categories.update(
        Category(
          id: foodId,
          type: CategoryType.expense,
          name: name,
          icon: local!.icon,
          color: local.color,
          isHidden: false,
        ),
      );
    }

    /// Edits the category, then claims the operation as a push would.
    Future<OutboxOperation> rename(String name) async {
      await edit(name);
      return (await queue.claim()).single;
    }

    Map<String, Object?> serverRecord({required String name, required String updatedAt}) => {
      ...server.record('category', foodId),
      'name': name,
      'version': 4,
      'updated_at': updatedAt,
    };

    test('a newer local edit is queued again on top of the server version', () async {
      final operation = await rename('Meals');
      final record = serverRecord(name: 'Dining', updatedAt: '2000-01-01T00:00:00.000Z');

      final report = await sync.resolveConflicts([
        (operation, SyncResult(SyncOutcome.conflict, version: 4, record: record)),
      ]);

      expect(report.requeued, 1);
      final row = (await phone.rows('sync_outbox')).single;
      expect(row['operation_status'], 'pending');
      expect(row['operation_type'], 'update');
      expect(row['base_version'], 4);
      expect((await phone.categories.getById(foodId))?.name, 'Meals');
    });

    test('a newer server edit replaces the local row and drops the operation', () async {
      final operation = await rename('Meals');
      final record = serverRecord(name: 'Dining', updatedAt: '2999-01-01T00:00:00.000Z');

      final report = await sync.resolveConflicts([
        (operation, SyncResult(SyncOutcome.conflict, version: 4, record: record)),
      ]);

      expect(report.serverWon, 1);
      expect(await phone.count('sync_outbox'), 0);
      expect((await phone.categories.getById(foodId))?.name, 'Dining');
      expect((await phone.rows('categories')).single['version'], 4);
    });

    test('an edit made elsewhere beats a delete made here', () async {
      await phone.transactions.delete(_lunchId);
      final operation = (await queue.claim()).single;
      final record = {...server.record('transaction', _lunchId), 'description': 'Team lunch', 'version': 3};

      await sync.resolveConflicts([(operation, SyncResult(SyncOutcome.conflict, version: 3, record: record))]);

      expect((await phone.transactions.getById(_lunchId))?.description, 'Team lunch');
      expect(await phone.count('sync_outbox'), 0);
    });

    test('an edit made here beats a delete made elsewhere', () async {
      final operation = await rename('Meals');

      await sync.resolveConflicts([(operation, const SyncResult(SyncOutcome.conflict, version: 2))]);

      final row = (await phone.rows('sync_outbox')).single;
      expect(row['operation_type'], 'insert');
      expect(row['base_version'], 0);
      expect(row['operation_status'], 'pending');
    });

    test('an edit made while the push was in flight goes next, on the server version', () async {
      final operation = await rename('Meals');
      await edit('Supper');
      final record = serverRecord(name: 'Dining', updatedAt: '2999-01-01T00:00:00.000Z');

      await sync.resolveConflicts([(operation, SyncResult(SyncOutcome.conflict, version: 4, record: record))]);

      final row = (await phone.rows('sync_outbox')).single;
      expect(row['operation_status'], 'pending');
      expect(row['base_version'], 4);
      expect(jsonDecode(row['payload']! as String)['name'], 'Supper');
    });
  });

  group('SyncService.pull', () {
    test('downloads every page, then applies them together', () async {
      final changes = everything();
      final remote = _PullRemote([
        SyncChangesPage(changes: changes.sublist(0, 1), cursor: 1, hasMore: true),
        SyncChangesPage(changes: changes.sublist(1), cursor: 3, hasMore: false),
      ]);

      await SyncService(OutboxQueue(phone.appDatabase), _Online(), remote, store: sync).pull();

      expect(remote.asked, [0, 1]);
      expect(await phone.count('transactions'), 1);
      expect(await sync.cursor(), 3);
    });

    test('starts again from 0 when the server asks for a full resync', () async {
      await sync.applyPull(const [], cursor: 99);
      final remote = _PullRemote([null, SyncChangesPage(changes: everything(), cursor: 3, hasMore: false)]);

      await SyncService(OutboxQueue(phone.appDatabase), _Online(), remote, store: sync).pull();

      expect(remote.asked, [99, 0]);
      expect(await sync.cursor(), 3);
    });
  });

  group('default categories created on a second phone', () {
    test('lose a conflict to an edit the user made on another phone', () async {
      final salaryDefault = DefaultCategory.salary;
      await phone.categories.addMissing([salaryDefault.toCategory('Salary')]);
      final operation = (await OutboxQueue(phone.appDatabase).claim()).single;
      final payload = jsonDecode(operation.payload!) as Map<String, Object?>;
      // Renamed on the other phone long ago (version 1), still older than now.
      final record = {...payload, 'name': 'Wages', 'version': 1, 'updated_at': '2020-01-01T00:00:00.000Z'};

      final report = await sync.resolveConflicts([
        (operation, SyncResult(SyncOutcome.conflict, version: 1, record: record)),
      ]);

      expect(report.serverWon, 1);
      expect((await phone.categories.getById(salaryDefault.id))?.name, 'Wages');
      expect(await phone.count('sync_outbox'), 0);
    });
  });

  test('hasPulled is false until the first pull, even an empty one', () async {
    expect(await sync.hasPulled(), isFalse);
    await sync.applyPull(const [], cursor: 0);
    expect(await sync.hasPulled(), isTrue);
    await sync.restartPull();
    expect(await sync.hasPulled(), isFalse);
  });
}
