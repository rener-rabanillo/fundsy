import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';

/// Deterministic identities for automated transactions.
///
/// Every device computes the same fingerprint for the same occurrence of the
/// same rule, and derives the row ID from it. So when two devices post the
/// same occurrence while offline, they create the *same* row (same ID, same
/// UNIQUE `automation_fingerprint`): locally the second insert is skipped, and
/// the server receives one row twice instead of two different rows.
///
/// Occurrences are keyed by calendar day, so editing a schedule's time can't
/// post the same day twice.
abstract final class AutomationFingerprint {
  /// The UUID v5 namespace for Fundsy automation IDs. Never change it: IDs
  /// already synced from other devices depend on it.
  static const String _namespace = '6f1e2a3c-5b7d-4c9e-8a1f-2d3c4b5a6e7f';

  /// One occurrence of a scheduled transaction. [leg] tells a transfer's
  /// `source` and `destination` legs apart, and names its `transfer` row.
  static String scheduledTransaction(String scheduleId, DateTime occurrence, {String? leg}) =>
      _hash(['scheduled_transaction', scheduleId, _day(occurrence), ?leg]);

  /// The earned-interest payout of [accountId] for the period ending on
  /// [periodEnd].
  static String earnedInterest(String accountId, DateTime periodEnd) =>
      _hash(['earned_interest', accountId, _day(periodEnd)]);

  /// The row ID for a fingerprint: a UUID v5, so it's the same everywhere.
  static String idFor(String fingerprint) => const Uuid().v5(_namespace, fingerprint);

  static String _hash(List<String> parts) => sha256.convert(utf8.encode(parts.join('|'))).toString();

  static String _day(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
