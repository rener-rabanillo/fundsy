import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/categories/domain/default_categories.dart';
import 'package:fundsy/features/statement_import/data/datasources/statement_file_reader.dart';
import 'package:fundsy/features/statement_import/domain/entities/statement_preview.dart';
import 'package:fundsy/features/statement_import/domain/services/statement_fingerprint.dart';
import 'package:fundsy/features/statement_import/domain/usecases/import_statement.dart';
import 'package:fundsy/features/statement_import/domain/usecases/preview_statement.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/validators/transaction_validator.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/fixtures.dart';

void main() {
  late FakeAccountRepository accounts;
  late FakeCategoryRepository categories;
  late FakeTransactionRepository transactions;
  late ImportStatement importStatement;
  late PreviewStatement previewStatement;
  final now = DateTime(2026, 12, 11, 18);

  setUp(() {
    accounts = FakeAccountRepository()..accounts[walletId] = wallet();
    categories = FakeCategoryRepository()
      ..categories[foodId] = food()
      ..categories[salaryId] = salary()
      ..categories[DefaultCategory.miscellaneousId] = DefaultCategory.miscellaneous.toCategory('Miscellaneous')
      ..categories[DefaultCategory.otherIncomeId] = DefaultCategory.otherIncome.toCategory('Other Income');
    transactions = FakeTransactionRepository();
    importStatement = ImportStatement(transactions, categories, TransactionValidator(accounts, categories));
    previewStatement = PreviewStatement(const StatementFileReader(), categories, transactions, currency);
  });

  Future<StatementPreview> preview(String csv, {String fileName = 'statement.csv'}) =>
      previewStatement(Uint8List.fromList(utf8.encode(csv)), accountId: walletId, fileName: fileName, now: now);

  group('PreviewStatement', () {
    test('rejects files that are neither CSV nor PDF', () async {
      await expectLater(
        preview('x', fileName: 'statement.xlsx'),
        throwsA(isA<RuleViolationException>().having((e) => e.code, 'code', AppErrorCode.statementUnsupportedFile)),
      );
    });

    test('rejects files over 5 MB', () async {
      await expectLater(
        previewStatement(
          Uint8List(PreviewStatement.maxFileBytes + 1),
          accountId: walletId,
          fileName: 'big.csv',
          now: now,
        ),
        throwsA(isA<RuleViolationException>().having((e) => e.code, 'code', AppErrorCode.statementTooLarge)),
      );
    });

    test('formatOf reads the extension case-insensitively', () {
      expect(PreviewStatement.formatOf('May.CSV'), isNotNull);
      expect(PreviewStatement.formatOf('May.Pdf'), isNotNull);
      expect(PreviewStatement.formatOf('May'), isNull);
    });
  });

  group('ImportStatement', () {
    const csv =
        'Date and time,Description,Debit,Credit,Category\n'
        '2026-12-01 09:30,Lunch,250.00,,\n'
        '2026-12-02 08:00,Pay,,1000,Salary\n';

    test('saves every record with its own category, or Miscellaneous / Other Income without one', () async {
      final statement = await preview(csv);

      final count = await importStatement(walletId, statement);

      expect(count, 2);
      final [lunch, pay] = transactions.transactions;
      expect(lunch.accountId, walletId);
      expect(lunch.categoryId, DefaultCategory.miscellaneousId);
      expect(lunch.side, EntrySide.debit);
      expect(lunch.amount, php(25000));
      expect(lunch.occurredAt, DateTime(2026, 12, 1, 9, 30));
      expect(lunch.kind, TransactionKind.standard);
      expect(pay.categoryId, salaryId);
      expect(pay.side, EntrySide.credit);
      expect(pay.amount, php(100000));
      expect(lunch.id, isNot(pay.id));
      expect(lunch.importFingerprint, isNotNull);
      expect(lunch.id, StatementFingerprint.idFor(lunch.importFingerprint!));
    });

    test('rows already imported are skipped and only the new ones are saved', () async {
      await importStatement(walletId, await preview(csv));

      final again = await preview('${csv}2026-12-03 10:00,Coffee,50,,\n');

      expect(again.records.map((record) => record.alreadyImported).toList(), [true, true, false]);
      expect(again.records.every((record) => record.passed), isTrue);
      expect((again.newCount, again.passedCount, again.failedCount, again.skippedCount), (1, 1, 0, 2));
      expect(again.allPassed, isTrue);
      expect(again.nothingNew, isFalse);
      expect(again.needingDefault(EntrySide.credit), 0);

      expect(await importStatement(walletId, again), 1);
      expect(transactions.transactions.map((t) => t.description), ['Lunch', 'Pay', 'Coffee']);
    });

    test('a statement whose rows are all imported has nothing new', () async {
      await importStatement(walletId, await preview(csv));

      final again = await preview(csv);

      expect(again.nothingNew, isTrue);
      expect(again.allPassed, isFalse);
      await expectLater(
        importStatement(walletId, again),
        throwsA(isA<RuleViolationException>().having((e) => e.code, 'code', AppErrorCode.statementNotReady)),
      );
      expect(transactions.transactions, hasLength(2));
    });

    test('a failing row that was already imported is skipped, not failed', () async {
      await importStatement(walletId, await preview(csv));

      // The category isn't part of the fingerprint: an unknown name now fails
      // the check, but the row is already in the account, so it's skipped.
      final renamed = await preview(csv.replaceFirst(',Salary', ',Wages'));

      expect(renamed.records[1].alreadyImported, isTrue);
      expect(renamed.records[1].passed, isFalse);
      expect(renamed.failedCount, 0);
      expect(renamed.nothingNew, isTrue);
    });

    test('identical rows in one statement are not duplicates of each other', () async {
      final statement = await preview(
        'Date and time,Description,Debit,Credit\n'
        '2026-12-01 09:30,Coffee,50,\n'
        '2026-12-01 09:30,coffee ,50,\n',
      );

      expect(statement.allPassed, isTrue);
      expect(statement.records[0].fingerprint, isNot(statement.records[1].fingerprint));
      expect(await importStatement(walletId, statement), 2);
    });

    test('the same row in another account is not a duplicate', () async {
      await importStatement(walletId, await preview(csv));

      final other = await previewStatement(
        Uint8List.fromList(utf8.encode(csv)),
        accountId: bankId,
        fileName: 'statement.csv',
        now: now,
      );

      expect(other.allPassed, isTrue);
    });

    test('refuses a statement with failed records', () async {
      final statement = await preview('Date and time,Description,Debit,Credit\n2026-12-01,,10,\n');

      await expectLater(
        importStatement(walletId, statement),
        throwsA(isA<RuleViolationException>().having((e) => e.code, 'code', AppErrorCode.statementNotReady)),
      );
      expect(transactions.transactions, isEmpty);
    });

    test('money in without a category goes to Other Income', () async {
      final statement = await preview('Date and time,Description,Debit,Credit\n2026-12-02 08:00,Refund,,120\n');

      expect(await importStatement(walletId, statement), 1);
      expect(transactions.transactions.single.categoryId, DefaultCategory.otherIncomeId);
    });

    test('fails and saves nothing when Miscellaneous is missing', () async {
      categories.categories.remove(DefaultCategory.miscellaneousId);
      final statement = await preview(csv);

      await expectLater(importStatement(walletId, statement), throwsStateError);
      expect(transactions.transactions, isEmpty);
    });

    test('refuses a closed account and saves nothing', () async {
      accounts.accounts[walletId] = wallet(isClosed: true);
      final statement = await preview(csv);

      await expectLater(importStatement(walletId, statement), throwsA(isA<RuleViolationException>()));
      expect(transactions.transactions, isEmpty);
    });
  });
}
