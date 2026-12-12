// Runs against a live fundsy-api; skipped unless FUNDSY_API_URL and FUNDSY_API_LOG are set
// (see helpers/api_test_server.dart). Run the files one at a time: --concurrency=1.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/core/domain/local_time.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/core/network/api_client.dart';
import 'package:fundsy/core/network/network_status.dart';
import 'package:fundsy/core/network/token_store.dart';
import 'package:fundsy/core/sync/outbox_queue.dart';
import 'package:fundsy/core/sync/sync_outbox.dart';
import 'package:fundsy/core/sync/sync_remote_datasource.dart';
import 'package:fundsy/core/sync/sync_service.dart';
import 'package:fundsy/core/sync/sync_store.dart';
import 'package:fundsy/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:fundsy/features/auth/data/repositories/remote_auth_repository.dart';
import 'package:fundsy/features/auth/domain/entities/auth_entities.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/goals/domain/entities/goal.dart';
import 'package:fundsy/features/plan/domain/entities/fund_location.dart';
import 'package:fundsy/features/preferences/data/datasources/preferences_sync_datasource.dart';
import 'package:fundsy/features/profile/data/datasources/profile_local_datasource.dart';
import 'package:fundsy/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:fundsy/features/reminders/domain/entities/reminder.dart';
import 'package:fundsy/features/scheduled_transactions/domain/entities/scheduled_transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';
import 'package:fundsy/features/transactions/domain/entities/transfer.dart';

import '../helpers/fixtures.dart';
import '../helpers/test_database.dart';
import 'helpers/api_test_server.dart';

const _password = 'Fundsy#2026';

const _lunchId = '01936f4e-0000-7000-8000-0000000000c1';
const _paydayId = '01936f4e-0000-7000-8000-0000000000c2';
const _transferId = '01936f4e-0000-7000-8000-0000000000d1';
const _sourceLegId = '01936f4e-0000-7000-8000-0000000000d2';
const _destinationLegId = '01936f4e-0000-7000-8000-0000000000d3';
const _goalId = '01936f4e-0000-7000-8000-0000000000b1';
const _scheduleId = '01936f4e-0000-7000-8000-0000000000e1';
const _reminderId = '01936f4e-0000-7000-8000-0000000000f1';

class _Online implements NetworkStatus {
  @override
  Future<bool> hasInternet() async => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Synced tables and the entity type each one syncs as.
const _tables = {
  'categories': 'category',
  'accounts': 'account',
  'transactions': 'transaction',
  'transfers': 'transfer',
  'goals': 'goal',
  'monthly_budget_allocations': 'budget_allocation',
  'scheduled_transactions': 'scheduled_transaction',
  'reminders': 'reminder',
  'profile': 'profile',
};

/// A device signed in to one account, with its own SQLite database (a file
/// for a second device: in-memory test databases share one connection).
class _Device {
  _Device({String? path}) : store = TestStore(path: path) {
    client = ApiClient(tokens, baseUrl: ApiTestServer.baseUrl!);
    auth = RemoteAuthRepository(
      AuthRemoteDatasource(client),
      tokens,
      database: store.appDatabase,
      clearSettings: () async {},
    );
    remote = ApiSyncRemoteDatasource(client);
  }

  final TestStore store;
  final tokens = MemoryTokenStore();
  late final ApiClient client;
  late final RemoteAuthRepository auth;
  late final ApiSyncRemoteDatasource remote;
  late final profiles = ProfileRepositoryImpl(ProfileLocalDatasource(store.appDatabase));

  Future<void> signedIn(AuthenticatedUser user) =>
      profiles.saveSignedIn(id: user.id, email: user.email, name: user.name, version: user.profileVersion);

  Future<SyncPushResult> push() => SyncService(OutboxQueue(store.appDatabase), _Online(), remote).push();

  /// What the app does: push, settle conflicts, pull and apply.
  Future<SyncReport> sync() =>
      SyncService(OutboxQueue(store.appDatabase), _Online(), remote, store: SyncStore(store.appDatabase)).sync();

  /// Every synced row in wire form, by `entity_type:id` (profile audit times
  /// left out: they're the server's).
  Future<Map<String, Map<String, Object?>>> snapshot() async => {
    for (final MapEntry(key: table, value: entityType) in _tables.entries)
      for (final row in await store.rows(table))
        '$entityType:${DbCodecs.decodeId(row['id'])}': {
          for (final MapEntry(:key, :value) in _wire(row).entries)
            if (entityType != 'profile' || (key != 'created_at' && key != 'updated_at')) key: value,
        },
  };

  Future<Map<String, Object?>> category(String id) async =>
      (await store.rows('categories', where: 'id = ?', whereArgs: [DbCodecs.encodeId(id)])).single;

  /// Every change after [since], following `has_more`.
  Future<({List<SyncChange> changes, int cursor})> pullAll({int since = 0, int limit = 500}) async {
    final changes = <SyncChange>[];
    var cursor = since;
    while (true) {
      final page = await remote.pull(since: cursor, limit: limit);
      changes.addAll(page.changes);
      cursor = page.cursor;
      if (!page.hasMore) return (changes: changes, cursor: cursor);
    }
  }

  /// The outbox rows the server didn't accept, with the reason it gave.
  Future<List<String>> rejected() async {
    final rows = await store.rows('sync_outbox');
    if (rows.isEmpty) return const [];
    final results =
        (await client.post(
              '/sync/push',
              body: {
                'operations': [
                  for (final row in rows)
                    {
                      'operation_id': DbCodecs.decodeId(row['operation_id']),
                      'operation_type': row['operation_type'],
                      'entity_type': row['entity_type'],
                      'entity_id': DbCodecs.decodeId(row['entity_id']),
                      'base_version': row['base_version'],
                      'payload': row['payload'] == null ? null : jsonDecode(row['payload'] as String),
                    },
                ],
              },
            ))['results']
            as List;
    return [
      for (var index = 0; index < rows.length; index++)
        '${rows[index]['entity_type']} ${rows[index]['operation_type']} '
            '(${rows[index]['operation_status']}): ${jsonEncode(results[index])}',
    ];
  }

  Future<void> close() async {
    client.close();
    await store.close();
  }
}

Future<AuthenticatedUser> _register(_Device device, String email) async {
  final challenge = await device.auth.signUp(preferredName: 'Sync Tester', email: email, password: _password);
  return device.auth.verifyCode(challenge, await ApiTestServer.latestCode(email, 'verify_email'));
}

/// A local row as the push payload carries it (UUID strings for BLOB ids).
Map<String, Object?> _wire(Map<String, Object?> row) =>
    jsonDecode(SyncOutbox.encodePayload(row)) as Map<String, Object?>;

Future<void> _seed(TestStore store) async {
  for (final category in [food(), salary()]) {
    await store.categories.add(category);
  }
  await store.accounts.add(wallet(), openingBalance: php(2500000), openingDate: DateTime(2026, 12, 1, 8));
  for (final account in [bank(), card(), savingsAsset()]) {
    await store.accounts.add(account);
  }
  await store.transactions.add(
    Transaction(
      id: _lunchId,
      accountId: walletId,
      categoryId: foodId,
      occurredAt: DateTime(2026, 12, 9, 12, 30),
      description: 'Lunch',
      side: EntrySide.debit,
      amount: php(25050),
      note: 'Ramen',
    ),
  );
  await store.transactions.add(
    Transaction(
      id: _paydayId,
      accountId: walletId,
      categoryId: salaryId,
      occurredAt: DateTime(2026, 12, 10, 9),
      description: 'Payday',
      side: EntrySide.credit,
      amount: php(5000000),
    ),
  );
  await store.transactions.addTransfer(
    Transfer(
      id: _transferId,
      sourceTransactionId: _sourceLegId,
      destinationTransactionId: _destinationLegId,
      sourceAccountId: walletId,
      destinationAccountId: bankId,
      amount: php(500000),
      occurredAt: DateTime(2026, 12, 8, 9),
      description: 'Transfer',
    ),
  );
  await store.goals.add(
    Goal(
      id: _goalId,
      name: 'Trip',
      icon: 'ic_travel',
      color: color,
      targetAmount: php(10000000),
      amountFunded: php(0),
      schedule: GoalSchedule(
        initialDate: DateTime(2026, 1, 1),
        contributionPeriod: Frequency.semiMonthly,
        termInMonths: 12,
        semiMonthlyDays: const SemiMonthlyDays(15, 30),
      ),
    ),
  );
  await store.plan.moveFunds(
    from: const MoneyBagLocation(),
    to: BudgetLocation(categoryId: foodId, month: YearMonth(2026, 12)),
    amount: php(300000),
  );
  await store.plan.moveFunds(from: const MoneyBagLocation(), to: const GoalLocation(_goalId), amount: php(100000));
  final schedule = ScheduledTransaction(
    id: _scheduleId,
    type: TransactionType.outflow,
    sourceAccountId: walletId,
    categoryId: foodId,
    description: 'Rent',
    amount: php(1500000),
    postingCycle: Frequency.monthly,
    startAt: DateTime(2026, 12, 31, 9),
  );
  await store.schedules.add(schedule.copyWith(nextOccurrenceAt: schedule.recurrence.firstOnOrAfter(schedule.startAt)));
  await store.reminders.save(
    Reminder(
      id: _reminderId,
      type: ReminderType.dailyLog,
      timing: ReminderTiming(offsetDays: 0, time: LocalTime(20, 0)),
    ),
  );
}

void main() {
  group('sync against fundsy-api', skip: ApiTestServer.skipReason, () {
    late _Device phone;
    late AuthenticatedUser user;

    setUp(() async {
      await ApiTestServer.resetRateLimits();
      phone = _Device();
      user = await _register(phone, ApiTestServer.uniqueEmail('sync'));
      await phone.signedIn(user);
    });

    tearDown(() => phone.close());

    test('every entity type pushes, and pulls back exactly as stored on the device', () async {
      await _seed(phone.store);
      await PreferencesSyncDatasource(phone.store.appDatabase)
          .queue({'theme': 'dark', 'language': 'fil', 'currency_code': 'USD', 'notifications_enabled': false});
      await phone.profiles.updateName('Ana Renamed');
      expect(await phone.store.count('sync_outbox'), greaterThan(15));

      expect(await phone.push(), SyncPushResult.pushed);
      final rejected = await phone.rejected();
      expect(rejected, isEmpty, reason: 'Every operation should be accepted:\n${rejected.join('\n')}');

      final pulled = await phone.pullAll();
      final byKey = {for (final change in pulled.changes) '${change.entityType}:${change.entityId}': change};

      final mismatches = <String>[];
      for (final MapEntry(key: table, value: entityType) in _tables.entries) {
        final rows = await phone.store.rows(table);
        expect(rows, isNotEmpty, reason: '$table has seeded rows');
        for (final row in rows) {
          final local = _wire(row);
          final change = byKey['$entityType:${local['id']}'];
          if (change == null || change.isDelete) {
            mismatches.add('$entityType ${local['id']}: missing from the pull');
            continue;
          }
          final record = change.record!;
          for (final MapEntry(:key, :value) in local.entries) {
            // The profile is the server's `users` row: its audit times are the server's own.
            if (entityType == 'profile' && (key == 'created_at' || key == 'updated_at')) continue;
            if (!record.containsKey(key)) {
              mismatches.add('$entityType.$key: not in the pulled record');
            } else if (record[key] != value) {
              mismatches.add('$entityType.$key: device ${jsonEncode(value)} ≠ server ${jsonEncode(record[key])}');
            }
          }
        }
      }
      expect(mismatches, isEmpty, reason: mismatches.join('\n'));

      final preferences = byKey['preferences:${user.id}']!.record!;
      expect(preferences, containsPair('currency_code', 'USD'));
      expect(preferences, containsPair('theme', 'dark'));
      expect(preferences['notifications_enabled'], anyOf(0, false));
    });

    test('a second device downloads everything, in pages', () async {
      await _seed(phone.store);
      expect(await phone.push(), SyncPushResult.pushed);
      expect(await phone.rejected(), isEmpty);

      final tablet = _Device();
      addTearDown(tablet.close);
      final loggedIn = await tablet.auth.logIn(email: user.email, password: _password);
      expect(loggedIn, isA<SignedIn>());

      final everything = await tablet.pullAll(limit: 3);
      final upserts = everything.changes.where((change) => !change.isDelete).toList();
      var localRows = 0;
      for (final table in _tables.keys) {
        localRows += await phone.store.count(table);
      }
      expect(upserts.length, localRows, reason: 'one change per row the phone holds');
      expect(everything.changes.map((change) => change.seq).toSet().length, everything.changes.length);

      // Nothing new since the cursor.
      final page = await tablet.remote.pull(since: everything.cursor);
      expect(page.changes, isEmpty);
      expect(page.cursor, everything.cursor);
      expect(page.hasMore, isFalse);
    });

    test('edits and deletes reach the server; a stale edit is a conflict', () async {
      await _seed(phone.store);
      await phone.push();
      final cursor = (await phone.pullAll()).cursor;

      await phone.store.categories.update(
        const Category(
          id: foodId,
          type: CategoryType.expense,
          name: 'Dining',
          icon: 'ic_food',
          color: color,
          isHidden: false,
        ),
      );
      await phone.store.goals.delete(_goalId);
      expect(await phone.push(), SyncPushResult.pushed);
      expect(await phone.rejected(), isEmpty);

      final changes = (await phone.pullAll(since: cursor)).changes;
      final category = changes.singleWhere((change) => change.entityId == foodId);
      expect(category.record!['name'], 'Dining');
      expect(
        category.version,
        (await phone.store.rows(
          'categories',
          where: 'id = ?',
          whereArgs: [DbCodecs.encodeId(foodId)],
        )).single['version'],
      );
      expect(changes.where((change) => change.entityId == _goalId).single.isDelete, isTrue);

      // An update based on a version the server no longer holds.
      final conflicted = await phone.client.post(
        '/sync/push',
        body: {
          'operations': [
            {
              'operation_id': '01936f4e-0000-7000-8000-00000000aa01',
              'operation_type': 'update',
              'entity_type': 'category',
              'entity_id': foodId,
              'base_version': 0,
              'payload': {'id': foodId, 'name': 'Stale', 'version': 1},
            },
          ],
        },
      );
      final result = (conflicted['results'] as List).single as Map<String, Object?>;
      expect(result['outcome'], 'conflict');
      expect((result['record'] as Map)['name'], 'Dining');
    });

    test('a retried batch is idempotent (same operation ids)', () async {
      await phone.store.categories.add(food());
      final queue = OutboxQueue(phone.store.appDatabase);
      final batch = await queue.claim();
      expect((await phone.remote.push(batch)).map((result) => result.outcome), [SyncOutcome.accepted]);
      // The app was killed before recording the outcome: the same batch again.
      final retried = await phone.remote.push(batch);
      expect(retried.map((result) => result.outcome), [SyncOutcome.accepted]);
      await queue.complete(batch, retried);
      expect(await phone.store.count('sync_outbox'), 0);
    });

    test('without a session the push is "unavailable" and nothing is lost', () async {
      await phone.store.categories.add(food());
      await phone.tokens.clear();
      expect(await phone.push(), SyncPushResult.unavailable);
      final rows = await phone.store.rows('sync_outbox');
      expect(rows.single['operation_status'], 'pending');
      expect(rows.single['attempts'], 0);
    });

    test('a cursor the server never handed out asks for a full resync', () async {
      await expectLater(phone.remote.pull(since: 999999), throwsA(isA<SyncResyncRequiredException>()));
    });

    test('profile ids follow the server; a pending name change still uploads', () async {
      final rows = await phone.store.rows('profile');
      expect(DbCodecs.decodeId(rows.single['id'] as Uint8List), user.id);
      await phone.profiles.updateName('New Name');
      expect(await phone.push(), SyncPushResult.pushed);
      expect(await phone.rejected(), isEmpty);
      final profile = (await phone.pullAll()).changes.singleWhere((change) => change.entityType == 'profile');
      expect(profile.record!['name'], 'New Name');
    });
    group('two devices', () {
      late _Device tablet;

      setUp(() async {
        final folder = Directory.systemTemp.createTempSync('fundsy_sync_');
        tablet = _Device(path: '${folder.path}${Platform.pathSeparator}tablet.db');
        addTearDown(() async {
          await tablet.close();
          folder.deleteSync(recursive: true);
        });
        final loggedIn = await tablet.auth.logIn(email: user.email, password: _password);
        await tablet.signedIn((loggedIn as SignedIn).user);
      });

      Future<void> rename(_Device device, String name) async {
        // Edits on two devices never share a millisecond in real life.
        await Future<void>.delayed(const Duration(milliseconds: 5));
        await device.store.categories.update(
          Category(id: foodId, type: CategoryType.expense, name: name, icon: 'ic_food', color: color, isHidden: false),
        );
      }

      test('the second device ends with exactly the rows the first one pushed', () async {
        await _seed(phone.store);
        expect((await phone.sync()).status, SyncPushResult.pushed);
        expect(await phone.rejected(), isEmpty);

        final report = await tablet.sync();
        expect(report.status, SyncPushResult.pushed);
        expect(report.entityTypes, containsAll(['account', 'transaction', 'transfer', 'goal', 'reminder']));
        expect(await tablet.store.count('sync_outbox'), 0, reason: 'pulled rows are never queued for upload');
        expect(await tablet.snapshot(), await phone.snapshot());

        // Nothing new: an up-to-date pull changes nothing.
        expect((await tablet.sync()).status, SyncPushResult.upToDate);
        // The phone's own changes come back as no-ops.
        final before = await phone.snapshot();
        await phone.sync();
        expect(await phone.snapshot(), before);
      });

      test('edits and deletes made on one device reach the other', () async {
        await _seed(phone.store);
        await phone.sync();
        await tablet.sync();

        await rename(phone, 'Dining');
        await phone.store.transactions.delete(_lunchId);
        await phone.sync();
        await tablet.sync();

        expect((await tablet.category(foodId))['name'], 'Dining');
        expect(await tablet.store.transactions.getById(_lunchId), isNull);
        expect(await tablet.snapshot(), await phone.snapshot());
      });

      test('newest edit wins: an older local edit gives way to the server', () async {
        await _seed(phone.store);
        await phone.sync();
        await tablet.sync();

        await rename(phone, 'Meals'); // older
        await rename(tablet, 'Dining'); // newer, and uploaded first
        await tablet.sync();
        await phone.sync();

        expect((await phone.category(foodId))['name'], 'Dining');
        expect(await phone.store.count('sync_outbox'), 0);
        await tablet.sync();
        expect(await tablet.snapshot(), await phone.snapshot());
      });

      test('newest edit wins: a newer local edit is uploaded over the server', () async {
        await _seed(phone.store);
        await phone.sync();
        await tablet.sync();

        await rename(tablet, 'Dining'); // older, but uploaded first
        await tablet.sync();
        await rename(phone, 'Meals'); // newer
        await phone.sync();

        expect((await phone.category(foodId))['name'], 'Meals');
        expect(await phone.store.count('sync_outbox'), 0);
        await tablet.sync();
        expect((await tablet.category(foodId))['name'], 'Meals');
        expect(await tablet.snapshot(), await phone.snapshot());
      });

      test('an edit beats a delete made on the other device', () async {
        await _seed(phone.store);
        await phone.sync();
        await tablet.sync();

        await tablet.store.transactions.delete(_lunchId);
        await tablet.sync();
        final lunch = (await phone.store.transactions.getById(_lunchId))!;
        await phone.store.transactions.update(
          Transaction(
            id: lunch.id,
            accountId: lunch.accountId,
            categoryId: lunch.categoryId,
            occurredAt: lunch.occurredAt,
            description: 'Team lunch',
            side: lunch.side,
            amount: lunch.amount,
          ),
        );
        await phone.sync();
        expect(await phone.store.count('sync_outbox'), 0, reason: (await phone.rejected()).join('\n'));

        await tablet.sync();
        expect((await tablet.store.transactions.getById(_lunchId))?.description, 'Team lunch');
      });

      test('pulled preferences are handed over, not queued again', () async {
        await PreferencesSyncDatasource(phone.store.appDatabase)
            .queue({'theme': 'dark', 'language': 'fil', 'currency_code': 'USD', 'notifications_enabled': false});
        await phone.sync();

        final report = await tablet.sync();
        expect(report.preferences, containsPair('currency_code', 'USD'));
        expect(await tablet.store.count('sync_outbox'), 0);
      });
    });
  });
}
