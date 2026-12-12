import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/features/preferences/data/datasources/preferences_sync_datasource.dart';
import 'package:fundsy/features/profile/data/datasources/profile_local_datasource.dart';
import 'package:fundsy/features/profile/data/repositories/profile_repository_impl.dart';

import '../../../../helpers/test_database.dart';

const _localId = '01936f4e-0000-7000-8000-000000000a01';
const _serverId = '01936f4e-0000-7000-8000-000000000a02';

void main() {
  late TestStore store;
  late ProfileRepositoryImpl profiles;

  setUp(() {
    store = TestStore();
    profiles = ProfileRepositoryImpl(ProfileLocalDatasource(store.appDatabase));
  });

  tearDown(() => store.close());

  test('a first sign-in stores the server profile without queuing an upload', () async {
    final profile = await profiles.saveSignedIn(id: _serverId, email: 'ana@example.test', name: 'Ana', version: 3);

    expect(profile.id, _serverId);
    expect(profile.name, 'Ana');
    final row = (await store.rows('profile')).single;
    expect(row['version'], 3);
    expect(await store.count('sync_outbox'), 0);
  });

  test('the same profile keeps its local name and only mirrors the email', () async {
    await profiles.saveSignedIn(id: _serverId, email: 'ana@example.test', name: 'Ana');
    await profiles.updateName('Ana Local');

    final profile = await profiles.saveSignedIn(id: _serverId, email: 'new@example.test', name: 'Ana Server');

    expect(profile.name, 'Ana Local');
    expect(profile.email, 'new@example.test');
    expect(await store.pendingOperation('profile', _serverId), 'update', reason: 'the edit still uploads');
  });

  test('another id replaces the profile; pending preferences move to it, its name change is dropped', () async {
    await profiles.saveSignedIn(id: _localId, email: 'ana@example.test', name: 'Ana');
    await profiles.updateName('Renamed');
    await PreferencesSyncDatasource(store.appDatabase).queue({'theme': 'dark'});

    await profiles.saveSignedIn(id: _serverId, email: 'ana@example.test', name: 'Ana Server', version: 1);

    final rows = await store.rows('profile');
    expect(rows.map((row) => DbCodecs.decodeId(row['id'])), [_serverId]);
    expect(rows.single['name'], 'Ana Server');
    expect(await store.pendingOperation('profile', _localId), isNull);
    expect(await store.pendingOperation('preferences', _localId), isNull);
    expect(await store.pendingOperation('preferences', _serverId), 'update');
  });
}
