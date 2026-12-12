import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/statement_import/domain/entities/statement_preview.dart';
import 'package:fundsy/features/statement_import/domain/entities/statement_table.dart';
import 'package:fundsy/features/statement_import/domain/services/statement_validator.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';

import '../../../../helpers/fixtures.dart';

const _headings = ['Date and time', 'Description', 'Debit', 'Credit'];

void main() {
  final now = DateTime(2026, 12, 11, 18);

  StatementPreview validate(List<List<String>> rows, {List<Category>? categories}) => StatementValidator(
    currency: currency,
    categories: categories ?? [food(), salary()],
    now: now,
  ).validate(StatementTable(rows), fileName: 'statement.csv');

  List<StatementIssueCode> codes(StatementRecord record) => record.issues.map((issue) => issue.code).toList();

  group('headings', () {
    test('match case-insensitively, ignore extra columns and accept aliases', () {
      final preview = validate([
        ['DATE_TIME', 'Reference', 'description', 'Debit ', 'credit', 'Balance'],
        ['2026-12-01 09:30', 'R1', 'Coffee', '120.50', '', '9,879.50'],
      ]);

      expect(preview.headingsPassed, isTrue);
      expect(preview.headings, containsAll(StatementValidator.requiredColumns));
      expect(preview.records.single.passed, isTrue);
      expect(preview.records.single.description, 'Coffee');
    });

    test('lists every missing required heading', () {
      final preview = validate([
        ['Date', 'Memo', 'Debit'],
        ['2026-12-01', 'Coffee', '120'],
      ]);

      expect(preview.headingsPassed, isFalse);
      expect(preview.allPassed, isFalse);
      expect(
        preview.headingIssues.first,
        const StatementIssue(StatementIssueCode.missingHeadings, {'columns': 'description,credit'}),
      );
    });

    test('flags a column given twice', () {
      final preview = validate([
        ['Date', 'Date and time', 'Description', 'Debit', 'Credit'],
        ['2026-12-01', '2026-12-01', 'Coffee', '120', ''],
      ]);

      expect(preview.headingIssues.single.code, StatementIssueCode.duplicateHeading);
      expect(preview.headingIssues.single.args['heading'], 'Date and time');
    });

    test('an empty file or one with only headings has no records', () {
      expect(validate([]).headingIssues.single.code, StatementIssueCode.noRecords);
      expect(validate([_headings]).headingIssues.single.code, StatementIssueCode.noRecords);
    });

    test('skips blank rows but keeps file row numbers', () {
      final preview = validate([
        [],
        _headings,
        ['', '', '', ''],
        ['2026-12-01 09:30', 'Coffee', '120', ''],
      ]);

      expect(preview.headingRow, 2);
      expect(preview.records.single.row, 4);
    });
  });

  group('records', () {
    test('a debit is money out and a credit money in', () {
      final preview = validate([
        _headings,
        ['2026-12-01 09:30', 'Coffee', '₱1,120.50', ''],
        ['2026/12/02 1:05 PM', 'Salary', '0.00', '25000'],
      ]);

      final [debit, credit] = preview.records;
      expect(debit.side, EntrySide.debit);
      expect(debit.amount, php(112050));
      expect(debit.occurredAt, DateTime(2026, 12, 1, 9, 30));
      expect(credit.side, EntrySide.credit);
      expect(credit.amount, php(2500000));
      expect(credit.occurredAt, DateTime(2026, 12, 2, 13, 5));
      expect(preview.allPassed, isTrue);
      expect(preview.needingDefault(EntrySide.debit), 1);
      expect(preview.needingDefault(EntrySide.credit), 1);
    });

    test('reads month-name dates', () {
      final preview = validate([
        _headings,
        ['Dec 1, 2026', 'A', '1', ''],
        ['01-Dec-2026', 'B', '1', ''],
        ['1 December 2026 2:30 PM', 'C', '1', ''],
        ['Sept 9 2026', 'D', '1', ''],
        ['Foo 9 2026', 'E', '1', ''],
        ['Feb 30, 2026', 'F', '1', ''],
      ]);

      expect(preview.records.take(4).map((record) => record.occurredAt), [
        DateTime(2026, 12, 1),
        DateTime(2026, 12, 1),
        DateTime(2026, 12, 1, 14, 30),
        DateTime(2026, 9, 9),
      ]);
      expect(codes(preview.records[4]), [StatementIssueCode.dateTimeInvalid]);
      expect(codes(preview.records[5]), [StatementIssueCode.dateTimeInvalid]);
    });

    test('accepts the column names banks commonly print', () {
      final preview = validate([
        ['Transaction Date', 'Particulars', 'Withdrawals', 'Deposits', 'Balance'],
        ['2026-12-01', 'ATM', '1,000.00', '', '5,000.00'],
      ]);

      expect(preview.headingsPassed, isTrue);
      expect(preview.records.single.amount, php(100000));
      expect(preview.records.single.side, EntrySide.debit);
    });

    test('takes the time from a separate Time column, or midnight', () {
      final preview = validate([
        ['Date', 'Time', 'Description', 'Debit', 'Credit'],
        ['2026-12-01', '14:15:30', 'Coffee', '120', ''],
        ['2026-12-02', '', 'Tea', '80', ''],
      ]);

      expect(preview.records[0].occurredAt, DateTime(2026, 12, 1, 14, 15, 30));
      expect(preview.records[1].occurredAt, DateTime(2026, 12, 2));
    });

    test('reports null required values', () {
      final record = validate([
        _headings,
        ['', '', '', ''],
        [' ', ' ', '', 'x'],
      ]).records.single;

      expect(codes(record), [
        StatementIssueCode.dateTimeMissing,
        StatementIssueCode.descriptionMissing,
        StatementIssueCode.amountInvalid,
      ]);
    });

    test('needs exactly one of debit and credit', () {
      final preview = validate([
        _headings,
        ['2026-12-01', 'Nothing', '', '0'],
        ['2026-12-01', 'Both', '10', '20'],
      ]);

      expect(codes(preview.records[0]), [StatementIssueCode.amountMissing]);
      expect(codes(preview.records[1]), [StatementIssueCode.amountInBoth]);
      expect(preview.failedCount, 2);
    });

    test('rejects invalid formats', () {
      final preview = validate([
        _headings,
        ['12/01/2026', 'US date', '10', ''],
        ['2026-02-30 10:00', 'No such day', '10', ''],
        ['2026-12-01 25:00', 'No such hour', '10', ''],
        ['2026-12-01', 'Too many decimals', '10.505', ''],
        ['2026-12-01', 'Negative', '-10', ''],
        ['2026-12-12', 'Future', '10', ''],
      ]);

      expect(
        preview.records[0].issues.single,
        const StatementIssue(StatementIssueCode.dateTimeInvalid, {'value': '12/01/2026'}),
      );
      expect(codes(preview.records[1]), [StatementIssueCode.dateTimeInvalid]);
      expect(codes(preview.records[2]), [StatementIssueCode.dateTimeInvalid]);
      expect(
        preview.records[3].issues.single,
        const StatementIssue(StatementIssueCode.amountInvalid, {'column': 'debit', 'value': '10.505'}),
      );
      expect(
        preview.records[4].issues.single,
        const StatementIssue(StatementIssueCode.amountNotPositive, {'column': 'debit'}),
      );
      expect(codes(preview.records[5]), [StatementIssueCode.dateTimeInFuture]);
    });

    test('flags a description that is too long and collapses whitespace', () {
      final preview = validate([
        _headings,
        ['2026-12-01', 'A' * (StatementValidator.maxDescriptionLength + 1), '10', ''],
        ['2026-12-01', '  Coffee \n  shop ', '10', ''],
      ]);

      expect(codes(preview.records[0]), [StatementIssueCode.descriptionTooLong]);
      expect(preview.records[1].description, 'Coffee shop');
    });

    test('matches a Category column to a visible category of the right type', () {
      final hidden = Category(
        id: '01936f4e-0000-7000-8000-0000000000a9',
        type: CategoryType.expense,
        name: 'Old',
        icon: 'ic_food',
        color: color,
        isHidden: true,
      );
      final preview = validate(
        [
          [..._headings, 'Category'],
          ['2026-12-01', 'Lunch', '10', '', 'food'],
          ['2026-12-01', 'Pay', '', '10', 'Salary'],
          ['2026-12-01', 'Wrong type', '', '10', 'Food'],
          ['2026-12-01', 'Hidden', '10', '', 'Old'],
          ['2026-12-01', 'None', '10', '', ''],
        ],
        categories: [food(), salary(), hidden],
      );

      expect(preview.records[0].category?.id, foodId);
      expect(preview.records[1].category?.id, salaryId);
      expect(
        preview.records[2].issues.single,
        const StatementIssue(StatementIssueCode.categoryUnknown, {'name': 'Food', 'type': 'income'}),
      );
      expect(codes(preview.records[3]), [StatementIssueCode.categoryUnknown]);
      expect(preview.records[4].passed, isTrue);
      expect(preview.needingDefault(EntrySide.debit), 2);
    });
  });
}
