import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/core/sync/sync_outbox.dart';

void main() {
  test('payload encodes blob ids as UUID strings', () {
    const id = '01936f4e-0000-7000-8000-000000000001';
    final payload = jsonDecode(
      SyncOutbox.encodePayload({'id': DbCodecs.encodeId(id), 'name': 'Wallet', 'balance': 1250, 'note': null}),
    ) as Map<String, Object?>;

    expect(payload, {'id': id, 'name': 'Wallet', 'balance': 1250, 'note': null});
  });
}
