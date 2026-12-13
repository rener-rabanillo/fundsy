import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/core/providers/local_data.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/test_database.dart';

void main() {
  late TestStore store;
  late ProviderContainer container;
  late int financeBuilds;
  late int notificationBuilds;

  late FutureProvider<int> categoryCount;
  late FutureProvider<int> notificationCount;

  setUp(() {
    store = TestStore();
    financeBuilds = 0;
    notificationBuilds = 0;
    categoryCount = FutureProvider<int>((ref) async {
      reloadOnChanges(ref, LocalTables.finance);
      financeBuilds++;
      return (await store.categories.getAll()).length;
    });
    notificationCount = FutureProvider<int>((ref) async {
      reloadOnChanges(ref, LocalTables.notifications);
      notificationBuilds++;
      return 0;
    });
    container = ProviderContainer(overrides: [appDatabaseProvider.overrideWithValue(store.appDatabase)]);
    container.listen(categoryCount, (_, _) {});
    container.listen(notificationCount, (_, _) {});
  });

  tearDown(() async {
    container.dispose();
    await store.close();
  });

  Future<int> read() async {
    // Let the change event arrive and the provider rebuild.
    await Future<void>.delayed(Duration.zero);
    return container.read(categoryCount.future);
  }

  test('creating, editing and deleting a record reloads the providers that read its table', () async {
    expect(await read(), 0);
    expect(financeBuilds, 1);

    await store.categories.add(food());
    expect(await read(), 1);
    expect(financeBuilds, 2);

    await store.categories.add(salary());
    expect(await read(), 2);

    await store.categories.delete(food().id);
    expect(await read(), 1);
    expect(financeBuilds, 4);
  });

  test('keeps the current value while reloading, so screens do not flash a spinner', () async {
    expect(await read(), 0);
    await store.categories.add(food());
    await Future<void>.delayed(Duration.zero);
    final during = container.read(categoryCount);
    expect(during.isLoading, isTrue, reason: 'the reload has started');
    // A refresh keeps AsyncData (screens switching on AsyncData keep their
    // content and form state), not AsyncLoading.
    expect(during, isA<AsyncData<int>>());
    expect(during.value, 0);
    expect(await read(), 1);
  });

  test('writes to other tables leave a provider alone', () async {
    await read();
    await container.read(notificationCount.future);
    expect(notificationBuilds, 1);

    await store.categories.add(food());
    await read();
    await container.read(notificationCount.future);
    expect(notificationBuilds, 1);
  });

  test('bookkeeping writes (outbox, sync cursor) reload nothing', () async {
    await read();
    await (await store.db).insert('sync_state', {'key': 'cursor', 'value': 5});
    await read();
    expect(financeBuilds, 1);
  });

  test('erasing the database reloads everything', () async {
    await read();
    await container.read(notificationCount.future);
    await store.appDatabase.deleteAll();
    await read();
    await container.read(notificationCount.future);
    expect(financeBuilds, 2);
    expect(notificationBuilds, 2);
  });
}
