import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/network/network_status.dart';
import 'package:fundsy/core/sync/outbox_queue.dart';
import 'package:fundsy/core/sync/sync_remote_datasource.dart';
import 'package:fundsy/core/sync/sync_service.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/test_database.dart';

class _FakeNetwork implements NetworkStatus {
  _FakeNetwork(this.online);

  bool online;

  @override
  Future<bool> hasInternet() async => online;

  @override
  Stream<bool> get onConnectionChange => const Stream.empty();
}

class _FakeRemote implements SyncRemoteDatasource {
  _FakeRemote(this.outcome);

  final SyncOutcome outcome;
  final pushed = <OutboxOperation>[];

  @override
  Future<List<SyncResult>> push(List<OutboxOperation> operations) async {
    pushed.addAll(operations);
    return [for (final _ in operations) SyncResult(outcome)];
  }

  @override
  Future<SyncChangesPage> pull({required int since, int limit = 500}) async =>
      SyncChangesPage(changes: const [], cursor: since, hasMore: false);
}

void main() {
  late TestStore store;
  late OutboxQueue queue;

  setUp(() async {
    store = TestStore();
    queue = OutboxQueue(store.appDatabase);
    await store.categories.add(food());
    await store.accounts.add(wallet());
  });

  tearDown(() => store.close());

  Future<List<String>> statuses() async => [
    for (final row in await store.rows('sync_outbox')) row['operation_status']! as String,
  ];

  test('nothing waiting', () async {
    await (await store.db).delete('sync_outbox');
    expect(
      await SyncService(queue, _FakeNetwork(true), _FakeRemote(SyncOutcome.accepted)).push(),
      SyncPushResult.upToDate,
    );
  });

  test('offline sends nothing', () async {
    final remote = _FakeRemote(SyncOutcome.accepted);
    expect(await SyncService(queue, _FakeNetwork(false), remote).push(), SyncPushResult.offline);
    expect(remote.pushed, isEmpty);
    expect(await statuses(), everyElement('pending'));
  });

  test('no server yet: changes stay pending, with no attempt counted', () async {
    final result = await SyncService(queue, _FakeNetwork(true), const UnconfiguredSyncRemoteDatasource()).push();
    expect(result, SyncPushResult.unavailable);
    expect(await statuses(), everyElement('pending'));
    expect((await store.rows('sync_outbox')).map((row) => row['attempts']), everyElement(0));
  });

  test('accepted operations leave the outbox', () async {
    final remote = _FakeRemote(SyncOutcome.accepted);
    expect(await SyncService(queue, _FakeNetwork(true), remote).push(), SyncPushResult.pushed);
    expect(remote.pushed.map((op) => op.entityType), containsAll(['category', 'account']));
    expect(await queue.countPending(), 0);
    expect(await store.count('sync_outbox'), 0);
  });

  test('failures are kept for retry and counted; without a store, conflicts count as failures', () async {
    await SyncService(queue, _FakeNetwork(true), _FakeRemote(SyncOutcome.failed)).push();
    expect(await statuses(), everyElement('failed'));
    expect((await store.rows('sync_outbox')).map((row) => row['attempts']), everyElement(1));
    expect(await queue.countPending(), greaterThan(0));

    await SyncService(queue, _FakeNetwork(true), _FakeRemote(SyncOutcome.conflict)).push();
    expect(await statuses(), everyElement('failed'));
    expect((await store.rows('sync_outbox')).map((row) => row['attempts']), everyElement(2));
  });

  test('claims are exclusive until completed or released', () async {
    final claimed = await queue.claim();
    expect(claimed, isNotEmpty);
    expect(await queue.claim(), isEmpty);
    await queue.releaseStale(); // recent claims belong to a running push
    expect(await queue.claim(), isEmpty);
    await queue.release(claimed);
    expect(await queue.claim(), hasLength(claimed.length));
  });

  test('countUnsent counts every operation the server has not accepted, claimed ones too', () async {
    final total = await store.count('sync_outbox');
    expect(total, greaterThan(0));
    await queue.claim(limit: 1);
    expect(await queue.countPending(), total - 1);
    expect(await queue.countUnsent(), total);
  });
}
