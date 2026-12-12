import 'package:money2/money2.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';

/// The columns an imported statement can have.
enum StatementColumn { dateTime, time, description, debit, credit, category }

enum StatementIssueCode {
  /// args: `columns` (the missing [StatementColumn] names, comma-separated).
  missingHeadings,

  /// args: `column`, `heading`.
  duplicateHeading,
  noRecords,

  /// args: `max`.
  tooManyRecords,
  dateTimeMissing,

  /// args: `value`.
  dateTimeInvalid,
  dateTimeInFuture,
  descriptionMissing,

  /// args: `max`.
  descriptionTooLong,
  amountMissing,
  amountInBoth,

  /// args: `column` (debit or credit), `value`.
  amountInvalid,

  /// args: `column` (debit or credit).
  amountNotPositive,

  /// args: `name`, `type` (`income` or `expense`).
  categoryUnknown,
}

/// Why a heading row or a record failed validation. The presentation layer
/// turns [code] and [args] into a localized sentence.
final class StatementIssue {
  const StatementIssue(this.code, [this.args = const {}]);

  final StatementIssueCode code;
  final Map<String, String> args;

  @override
  bool operator ==(Object other) =>
      other is StatementIssue &&
      other.code == code &&
      other.args.length == args.length &&
      other.args.entries.every((entry) => args[entry.key] == entry.value);

  @override
  int get hashCode => Object.hash(code, Object.hashAllUnordered(args.entries.map((e) => '${e.key}=${e.value}')));

  @override
  String toString() => 'StatementIssue($code, $args)';
}

/// One data row of the statement after validation. The values are null when
/// they couldn't be read; [issues] says why.
final class StatementRecord {
  const StatementRecord({
    required this.row,
    required this.issues,
    this.occurredAt,
    this.description,
    this.side,
    this.amount,
    this.category,
    this.fingerprint,
    this.alreadyImported = false,
  });

  /// 1-based row number in the file (the heading row included).
  final int row;
  final DateTime? occurredAt;
  final String? description;
  final EntrySide? side;

  /// Always positive. [side] gives the direction.
  final Money? amount;

  /// The category named in the file's Category column, if any. Records
  /// without one use the default category picked for their side.
  final Category? category;

  /// Identifies this row for duplicate detection (see
  /// `StatementFingerprint`). Null until every value could be read.
  final String? fingerprint;
  final List<StatementIssue> issues;

  /// This row is already stored in the account (same fingerprint), so the
  /// import skips it instead of failing.
  final bool alreadyImported;

  bool get passed => issues.isEmpty;

  /// Not already imported: the import saves it, so it has to pass.
  bool get isNew => !alreadyImported;

  StatementRecord copyWith({String? fingerprint, List<StatementIssue>? issues, bool? alreadyImported}) =>
      StatementRecord(
        row: row,
        issues: issues ?? this.issues,
        occurredAt: occurredAt,
        description: description,
        side: side,
        amount: amount,
        category: category,
        fingerprint: fingerprint ?? this.fingerprint,
        alreadyImported: alreadyImported ?? this.alreadyImported,
      );
}

/// A validated statement: the heading check and every record's result.
final class StatementPreview {
  const StatementPreview({
    required this.fileName,
    required this.headingRow,
    required this.headings,
    required this.headingIssues,
    required this.records,
  });

  final String fileName;

  /// 1-based row number of the heading row (0 when the file is empty).
  final int headingRow;

  /// The columns found in the heading row.
  final Set<StatementColumn> headings;

  /// Problems with the heading row or the file as a whole.
  final List<StatementIssue> headingIssues;
  final List<StatementRecord> records;

  StatementPreview withRecords(List<StatementRecord> records) => StatementPreview(
    fileName: fileName,
    headingRow: headingRow,
    headings: headings,
    headingIssues: headingIssues,
    records: records,
  );

  bool get headingsPassed => headingIssues.isEmpty;

  /// The records the import would save: every one not already imported.
  Iterable<StatementRecord> get newRecords => records.where((record) => record.isNew);

  int get newCount => newRecords.length;

  int get passedCount => newRecords.where((record) => record.passed).length;

  int get failedCount => newCount - passedCount;

  /// Rows already imported into the account, skipped by the import.
  int get skippedCount => records.length - newCount;

  /// The file is valid but every record was already imported.
  bool get nothingNew => headingsPassed && records.isNotEmpty && newCount == 0;

  /// Every new record passed, so they can be imported.
  bool get allPassed => headingsPassed && newCount > 0 && failedCount == 0;

  /// How many new records on [side] have no category of their own and need
  /// the default category for that side.
  int needingDefault(EntrySide side) =>
      newRecords.where((record) => record.side == side && record.category == null).length;
}
