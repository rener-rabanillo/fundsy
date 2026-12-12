import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:money2/money2.dart';
import 'package:uuid/uuid.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';

/// Deterministic identities for transactions imported from bank statements,
/// like `AutomationFingerprint` for automated ones.
///
/// The same statement row imported into the same account always gives the
/// same fingerprint, so importing a statement twice (or two statements that
/// overlap) is caught: the fingerprint is UNIQUE in `transactions`, and the
/// row ID is a UUID v5 of it, so two devices importing the same row offline
/// create the same row and the server can dedupe it.
///
/// [occurrence] tells identical rows of one statement apart (two ₱50 coffees
/// at the same minute): the first is 0, the next 1, and so on.
abstract final class StatementFingerprint {
  /// The UUID v5 namespace for imported rows. Never change it: IDs already
  /// synced from other devices depend on it.
  static const String _namespace = '3b9d6c2e-8f41-4a57-9e0c-71d2a5f4b8e3';

  static String of({
    required String accountId,
    required DateTime occurredAt,
    required EntrySide side,
    required Money amount,
    required String description,
    required int occurrence,
  }) => sha256
      .convert(
        utf8.encode(
          [
            'statement_import',
            accountId,
            _localDateTime(occurredAt),
            side.name,
            '${amount.minorUnits}',
            normalizeDescription(description),
            '$occurrence',
          ].join('|'),
        ),
      )
      .toString();

  /// The row ID for a fingerprint: a UUID v5, so it's the same everywhere.
  static String idFor(String fingerprint) => const Uuid().v5(_namespace, fingerprint);

  /// Lowercase with runs of whitespace collapsed, so spacing and case
  /// differences between exports don't hide a duplicate.
  static String normalizeDescription(String description) =>
      description.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

  static String _localDateTime(DateTime value) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${value.year.toString().padLeft(4, '0')}-${two(value.month)}-${two(value.day)}'
        'T${two(value.hour)}:${two(value.minute)}:${two(value.second)}';
  }
}
