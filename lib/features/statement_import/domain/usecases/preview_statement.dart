import 'dart:typed_data';

import 'package:money2/money2.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/categories/domain/repositories/category_repository.dart';
import 'package:fundsy/features/statement_import/domain/entities/statement_preview.dart';
import 'package:fundsy/features/statement_import/domain/entities/statement_table.dart';
import 'package:fundsy/features/statement_import/domain/repositories/statement_reader.dart';
import 'package:fundsy/features/statement_import/domain/services/statement_fingerprint.dart';
import 'package:fundsy/features/statement_import/domain/services/statement_validator.dart';
import 'package:fundsy/features/transactions/domain/repositories/transaction_repository.dart';

/// Reads an uploaded bank statement and validates every record for
/// [accountId]. Rows already imported into that account are marked
/// `alreadyImported` and skipped (see `StatementFingerprint`). Nothing is saved: the user reviews the
/// result and confirms with `ImportStatement`.
class PreviewStatement {
  const PreviewStatement(this._reader, this._categories, this._transactions, this._currency);

  final StatementReader _reader;
  final CategoryRepository _categories;
  final TransactionRepository _transactions;
  final Currency _currency;

  /// 5 MiB: far above any monthly statement, low enough to read in memory.
  static const int maxFileBytes = 5 * 1024 * 1024;

  /// The format for [fileName]'s extension, or null when it's neither CSV
  /// nor PDF.
  static StatementFormat? formatOf(String fileName) {
    final dot = fileName.lastIndexOf('.');
    if (dot < 0) return null;
    return switch (fileName.substring(dot + 1).toLowerCase()) {
      'csv' => StatementFormat.csv,
      'pdf' => StatementFormat.pdf,
      _ => null,
    };
  }

  /// [password] opens a password-protected PDF.
  Future<StatementPreview> call(
    Uint8List bytes, {
    required String accountId,
    required String fileName,
    String? password,
    DateTime? now,
  }) async {
    final format = formatOf(fileName);
    if (format == null) {
      throw const RuleViolationException(
        'Upload a CSV or PDF bank statement.',
        code: AppErrorCode.statementUnsupportedFile,
      );
    }
    if (bytes.length > maxFileBytes) {
      throw const RuleViolationException('The file is larger than 5 MB.', code: AppErrorCode.statementTooLarge);
    }

    final table = await _reader.read(bytes, format, password: password);
    final categories = await _categories.getAll();
    final preview = StatementValidator(
      currency: _currency,
      categories: categories,
      now: now ?? DateTime.now(),
    ).validate(table, fileName: fileName);
    return _markDuplicates(preview, accountId);
  }

  /// Fingerprints every fully read record, numbering identical rows of this
  /// file 0, 1, 2…, then marks the ones already stored as skipped.
  Future<StatementPreview> _markDuplicates(StatementPreview preview, String accountId) async {
    final occurrences = <String, int>{};
    final fingerprinted = [
      for (final record in preview.records)
        if (record case StatementRecord(:final occurredAt?, :final side?, :final amount?, :final description?))
          record.copyWith(
            fingerprint: StatementFingerprint.of(
              accountId: accountId,
              occurredAt: occurredAt,
              side: side,
              amount: amount,
              description: description,
              occurrence: _nextOccurrence(occurrences, occurredAt, side, amount, description),
            ),
          )
        else
          record,
    ];

    final stored = await _transactions.findImportFingerprints(fingerprinted.map((r) => r.fingerprint).nonNulls);
    if (stored.isEmpty) return preview.withRecords(fingerprinted);
    return preview.withRecords([
      for (final record in fingerprinted)
        stored.contains(record.fingerprint) ? record.copyWith(alreadyImported: true) : record,
    ]);
  }

  static int _nextOccurrence(Map<String, int> seen, DateTime at, Object side, Money amount, String description) {
    final key = '$at|$side|${amount.minorUnits}|${StatementFingerprint.normalizeDescription(description)}';
    final occurrence = seen[key] ?? 0;
    seen[key] = occurrence + 1;
    return occurrence;
  }
}
