import 'package:money2/money2.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/statement_import/domain/entities/statement_preview.dart';
import 'package:fundsy/features/statement_import/domain/entities/statement_table.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';

/// Checks a statement table row by row: the heading row must name the
/// required columns, and each record needs a valid date and time, a
/// description and exactly one positive amount (debit or credit).
///
/// Headings are matched case-insensitively, ignoring spaces, `_`, `-` and
/// `&`. Extra columns (balance, reference…) are ignored.
class StatementValidator {
  const StatementValidator({required this.currency, required this.categories, required this.now});

  final Currency currency;

  /// The categories a Category column may name. Hidden ones are ignored.
  final List<Category> categories;
  final DateTime now;

  static const int maxRecords = 5000;
  static const int maxDescriptionLength = 255;

  static const Set<StatementColumn> requiredColumns = {
    StatementColumn.dateTime,
    StatementColumn.description,
    StatementColumn.debit,
    StatementColumn.credit,
  };

  /// The names banks commonly print for each column, normalized.
  static const Map<String, StatementColumn> _headingAliases = {
    'date and time': StatementColumn.dateTime,
    'date time': StatementColumn.dateTime,
    'datetime': StatementColumn.dateTime,
    'date': StatementColumn.dateTime,
    'transaction date': StatementColumn.dateTime,
    'txn date': StatementColumn.dateTime,
    'time': StatementColumn.time,
    'description': StatementColumn.description,
    'details': StatementColumn.description,
    'particulars': StatementColumn.description,
    'transaction details': StatementColumn.description,
    'transaction description': StatementColumn.description,
    'debit': StatementColumn.debit,
    'debits': StatementColumn.debit,
    'withdrawal': StatementColumn.debit,
    'withdrawals': StatementColumn.debit,
    'money out': StatementColumn.debit,
    'credit': StatementColumn.credit,
    'credits': StatementColumn.credit,
    'deposit': StatementColumn.credit,
    'deposits': StatementColumn.credit,
    'money in': StatementColumn.credit,
    'category': StatementColumn.category,
  };

  /// The column a heading names, or null for a column that's ignored.
  static StatementColumn? columnFor(String heading) => _headingAliases[normalizeHeading(heading)];

  /// `YYYY-MM-DD` or `YYYY/MM/DD`, optionally followed by a time.
  static final RegExp _dateTime = RegExp(
    r'^(\d{4})[-/](\d{1,2})[-/](\d{1,2})(?:[ T]+(\d{1,2}):(\d{2})(?::(\d{2}))?\s*([AaPp][Mm])?)?$',
  );

  /// `1 Dec 2026`, `01-Dec-2026`, `1 December, 2026`, optionally followed
  /// by a time.
  static final RegExp _dayMonthYear = RegExp(
    r'^(\d{1,2})[ \-]+([A-Za-z]{3,9})\.?[ \-,]+(\d{4})(?:[ T]+(\d{1,2}):(\d{2})(?::(\d{2}))?\s*([AaPp][Mm])?)?$',
  );

  /// `Dec 1, 2026`, `December 01 2026`, optionally followed by a time.
  static final RegExp _monthDayYear = RegExp(
    r'^([A-Za-z]{3,9})\.?[ \-]+(\d{1,2}),?[ \-]+(\d{4})(?:[ T]+(\d{1,2}):(\d{2})(?::(\d{2}))?\s*([AaPp][Mm])?)?$',
  );

  static const List<String> _months = [
    'january',
    'february',
    'march',
    'april',
    'may',
    'june',
    'july',
    'august',
    'september',
    'october',
    'november',
    'december',
  ];

  /// 1–12 for an English month name or its first three letters (`Sept`
  /// too), else null.
  static int? _month(String name) {
    final lower = name.toLowerCase();
    if (lower.length < 3) return null;
    for (var index = 0; index < _months.length; index++) {
      final month = _months[index];
      if (month == lower || (lower.length <= month.length && month.startsWith(lower) && lower.length >= 3)) {
        return index + 1;
      }
    }
    return null;
  }

  static final RegExp _time = RegExp(r'^(\d{1,2}):(\d{2})(?::(\d{2}))?\s*([AaPp][Mm])?$');
  static final RegExp _decimal = RegExp(r'^-?\d+(?:\.(\d+))?$');

  StatementPreview validate(StatementTable table, {required String fileName}) {
    final rows = table.rows;
    final headingIndex = rows.indexWhere((row) => !_isBlank(row));
    if (headingIndex < 0) {
      return StatementPreview(
        fileName: fileName,
        headingRow: 0,
        headings: const {},
        headingIssues: const [StatementIssue(StatementIssueCode.noRecords)],
        records: const [],
      );
    }

    final headingIssues = <StatementIssue>[];
    final columns = <StatementColumn, int>{};
    final headingCells = rows[headingIndex];
    for (var index = 0; index < headingCells.length; index++) {
      final column = columnFor(headingCells[index]);
      if (column == null) continue;
      if (columns.containsKey(column)) {
        headingIssues.add(
          StatementIssue(StatementIssueCode.duplicateHeading, {
            'column': column.name,
            'heading': headingCells[index].trim(),
          }),
        );
        continue;
      }
      columns[column] = index;
    }

    final missing = requiredColumns.where((column) => !columns.containsKey(column)).toList();
    if (missing.isNotEmpty) {
      headingIssues.insert(
        0,
        StatementIssue(StatementIssueCode.missingHeadings, {'columns': missing.map((c) => c.name).join(',')}),
      );
    }

    final records = <StatementRecord>[];
    for (var index = headingIndex + 1; index < rows.length; index++) {
      if (_isBlank(rows[index])) continue;
      records.add(_validateRecord(index + 1, rows[index], columns));
    }

    if (records.isEmpty) headingIssues.add(const StatementIssue(StatementIssueCode.noRecords));
    if (records.length > maxRecords) {
      headingIssues.add(StatementIssue(StatementIssueCode.tooManyRecords, {'max': '$maxRecords'}));
    }

    return StatementPreview(
      fileName: fileName,
      headingRow: headingIndex + 1,
      headings: columns.keys.toSet(),
      headingIssues: headingIssues,
      records: records,
    );
  }

  /// Lowercase, with `_`, `-` and `&` read as spaces and runs of spaces
  /// collapsed: `Date_And_Time` and `date & time` both give `date and time`
  /// or `date time`.
  static String normalizeHeading(String heading) => heading
      .replaceAll('\uFEFF', '')
      .toLowerCase()
      .replaceAll(RegExp(r'[_\-&]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  StatementRecord _validateRecord(int row, List<String> cells, Map<StatementColumn, int> columns) {
    String? cell(StatementColumn column) {
      final index = columns[column];
      if (index == null || index >= cells.length) return null;
      final value = cells[index].trim();
      return value.isEmpty ? null : value;
    }

    final issues = <StatementIssue>[];

    // Date and time.
    DateTime? occurredAt;
    if (columns.containsKey(StatementColumn.dateTime)) {
      final value = cell(StatementColumn.dateTime);
      if (value == null) {
        issues.add(const StatementIssue(StatementIssueCode.dateTimeMissing));
      } else {
        occurredAt = _parseDateTime(value, cell(StatementColumn.time));
        if (occurredAt == null) {
          final time = cell(StatementColumn.time);
          issues.add(
            StatementIssue(StatementIssueCode.dateTimeInvalid, {'value': time == null ? value : '$value $time'}),
          );
        } else if (occurredAt.isAfter(now)) {
          issues.add(const StatementIssue(StatementIssueCode.dateTimeInFuture));
        }
      }
    }

    // Description.
    String? description;
    if (columns.containsKey(StatementColumn.description)) {
      description = cell(StatementColumn.description)?.replaceAll(RegExp(r'\s+'), ' ');
      if (description == null) {
        issues.add(const StatementIssue(StatementIssueCode.descriptionMissing));
      } else if (description.length > maxDescriptionLength) {
        issues.add(StatementIssue(StatementIssueCode.descriptionTooLong, {'max': '$maxDescriptionLength'}));
      }
    }

    // Debit or credit.
    EntrySide? side;
    Money? amount;
    if (columns.containsKey(StatementColumn.debit) && columns.containsKey(StatementColumn.credit)) {
      final debit = _readAmount(cell(StatementColumn.debit), StatementColumn.debit, issues);
      final credit = _readAmount(cell(StatementColumn.credit), StatementColumn.credit, issues);
      if (debit.valid && credit.valid) {
        switch ((debit.amount, credit.amount)) {
          case (null, null):
            issues.add(const StatementIssue(StatementIssueCode.amountMissing));
          case (final Money value, null):
            side = EntrySide.debit;
            amount = value;
          case (null, final Money value):
            side = EntrySide.credit;
            amount = value;
          case (_, _):
            issues.add(const StatementIssue(StatementIssueCode.amountInBoth));
        }
      }
    }

    // Optional category, matched by name among visible categories of the
    // record's type.
    Category? category;
    final categoryName = cell(StatementColumn.category);
    if (categoryName != null && side != null) {
      final type = side == EntrySide.debit ? CategoryType.expense : CategoryType.income;
      final wanted = categoryName.toLowerCase();
      category = categories
          .where((c) => !c.isHidden && c.type == type && c.name.trim().toLowerCase() == wanted)
          .firstOrNull;
      if (category == null) {
        issues.add(StatementIssue(StatementIssueCode.categoryUnknown, {'name': categoryName, 'type': type.name}));
      }
    }

    return StatementRecord(
      row: row,
      issues: issues,
      occurredAt: occurredAt,
      description: description,
      side: side,
      amount: amount,
      category: category,
    );
  }

  /// A blank cell or zero reads as no amount. Strips the currency symbol or
  /// code and thousands separators. Adds an issue and returns `valid: false`
  /// for anything else that isn't a positive decimal.
  ({bool valid, Money? amount}) _readAmount(String? value, StatementColumn column, List<StatementIssue> issues) {
    if (value == null) return (valid: true, amount: null);
    final cleaned = value
        .replaceAll(currency.symbol, '')
        .replaceAll(RegExp(RegExp.escape(currency.isoCode), caseSensitive: false), '')
        .replaceAll(',', '')
        .replaceAll(RegExp(r'\s'), '');
    final match = _decimal.firstMatch(cleaned);
    final fraction = match?.group(1);
    if (match == null || (fraction != null && fraction.length > currency.decimalDigits)) {
      issues.add(StatementIssue(StatementIssueCode.amountInvalid, {'column': column.name, 'value': value}));
      return (valid: false, amount: null);
    }

    final Money money;
    try {
      money = Money.parseWithCurrency(cleaned, currency);
    } catch (_) {
      issues.add(StatementIssue(StatementIssueCode.amountInvalid, {'column': column.name, 'value': value}));
      return (valid: false, amount: null);
    }
    if (money.isZero) return (valid: true, amount: null);
    if (money.isNegative) {
      issues.add(StatementIssue(StatementIssueCode.amountNotPositive, {'column': column.name}));
      return (valid: false, amount: null);
    }
    return (valid: true, amount: money);
  }

  /// Reads `YYYY-MM-DD`, `1 Dec 2026` or `Dec 1, 2026`, each optionally
  /// followed by `HH:MM[:SS][ AM/PM]`. When the value has no time, it comes
  /// from [time] (a separate Time column) or defaults to midnight. Numeric
  /// day/month orders (`12/03/2026`) are rejected: they're ambiguous.
  /// Returns null for an unreadable or impossible date or time.
  static DateTime? _parseDateTime(String value, String? time) {
    final int year;
    final int month;
    final int day;
    final RegExpMatch match;
    if (_dateTime.firstMatch(value) case final iso?) {
      match = iso;
      year = int.parse(iso.group(1)!);
      month = int.parse(iso.group(2)!);
      day = int.parse(iso.group(3)!);
    } else if (_dayMonthYear.firstMatch(value) case final dmy?) {
      final named = _month(dmy.group(2)!);
      if (named == null) return null;
      match = dmy;
      year = int.parse(dmy.group(3)!);
      month = named;
      day = int.parse(dmy.group(1)!);
    } else if (_monthDayYear.firstMatch(value) case final mdy?) {
      final named = _month(mdy.group(1)!);
      if (named == null) return null;
      match = mdy;
      year = int.parse(mdy.group(3)!);
      month = named;
      day = int.parse(mdy.group(2)!);
    } else {
      return null;
    }

    (int, int, int)? clock;
    if (match.group(4) != null) {
      clock = _clock(match.group(4)!, match.group(5)!, match.group(6), match.group(7));
      if (clock == null) return null;
    } else if (time != null) {
      final timeMatch = _time.firstMatch(time);
      if (timeMatch == null) return null;
      clock = _clock(timeMatch.group(1)!, timeMatch.group(2)!, timeMatch.group(3), timeMatch.group(4));
      if (clock == null) return null;
    }
    final (hour, minute, second) = clock ?? (0, 0, 0);

    if (year < 1970) return null;
    final result = DateTime(year, month, day, hour, minute, second);
    // DateTime rolls invalid dates over (Feb 30 → Mar 2): reject those.
    if (result.year != year || result.month != month || result.day != day) return null;
    return result;
  }

  static (int, int, int)? _clock(String hourText, String minuteText, String? secondText, String? meridiem) {
    var hour = int.parse(hourText);
    final minute = int.parse(minuteText);
    final second = secondText == null ? 0 : int.parse(secondText);
    if (minute > 59 || second > 59) return null;
    if (meridiem != null) {
      if (hour < 1 || hour > 12) return null;
      final pm = meridiem.toLowerCase() == 'pm';
      hour = hour % 12 + (pm ? 12 : 0);
    } else if (hour > 23) {
      return null;
    }
    return (hour, minute, second);
  }

  static bool _isBlank(List<String> row) => row.every((cell) => cell.trim().isEmpty);
}
