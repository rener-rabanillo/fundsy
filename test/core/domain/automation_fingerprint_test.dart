import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/core/domain/automation_fingerprint.dart';

void main() {
  const scheduleId = '01936f4e-0000-7000-8000-0000000000e1';
  const accountId = '01936f4e-0000-7000-8000-000000000005';

  test('the same occurrence always has the same fingerprint and ID', () {
    final a = AutomationFingerprint.scheduledTransaction(scheduleId, DateTime(2026, 12, 5, 8));
    final b = AutomationFingerprint.scheduledTransaction(scheduleId, DateTime(2026, 12, 5, 8));
    expect(a, b);
    expect(a, matches(RegExp(r'^[0-9a-f]{64}$')));
    expect(AutomationFingerprint.idFor(a), AutomationFingerprint.idFor(b));
  });

  test('occurrences are keyed by day, so a time change can’t repost the same day', () {
    expect(
      AutomationFingerprint.scheduledTransaction(scheduleId, DateTime(2026, 12, 5, 8)),
      AutomationFingerprint.scheduledTransaction(scheduleId, DateTime(2026, 12, 5, 21, 30)),
    );
    expect(
      AutomationFingerprint.scheduledTransaction(scheduleId, DateTime(2026, 12, 5)),
      isNot(AutomationFingerprint.scheduledTransaction(scheduleId, DateTime(2026, 12, 6))),
    );
  });

  test('transfer legs, rules and kinds never collide', () {
    final day = DateTime(2026, 12, 5);
    final fingerprints = {
      AutomationFingerprint.scheduledTransaction(scheduleId, day),
      AutomationFingerprint.scheduledTransaction(scheduleId, day, leg: 'source'),
      AutomationFingerprint.scheduledTransaction(scheduleId, day, leg: 'destination'),
      AutomationFingerprint.scheduledTransaction(scheduleId, day, leg: 'transfer'),
      AutomationFingerprint.earnedInterest(scheduleId, day),
      AutomationFingerprint.earnedInterest(accountId, day),
    };
    expect(fingerprints, hasLength(6));
  });

  test('IDs are UUID v5 and fit the 16-byte id columns', () {
    final id = AutomationFingerprint.idFor(AutomationFingerprint.earnedInterest(accountId, DateTime(2026, 2, 1)));
    expect(id[14], '5');
    expect(DbCodecs.encodeId(id), hasLength(16));
  });
}
