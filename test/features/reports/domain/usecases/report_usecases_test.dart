import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/reports/domain/entities/report_period.dart';
import 'package:fundsy/features/reports/domain/usecases/get_income_expense_report.dart';
import 'package:fundsy/features/reports/domain/usecases/get_most_spent_categories.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:money2/money2.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/fixtures.dart';

const transportId = '01936f4e-0000-7000-8000-0000000000a3';
const billsId = '01936f4e-0000-7000-8000-0000000000a4';

void main() {
  late FakeTransactionRepository transactions;
  late FakeCategoryRepository categories;
  var nextId = 0;
  final today = DateTime(2026, 12, 11); // Friday; week Dec 6–12

  void add(
    String categoryId,
    EntrySide side,
    int minorUnits,
    DateTime at, {
    String accountId = walletId,
    TransactionKind kind = TransactionKind.standard,
  }) {
    transactions.transactions.add(
      Transaction(
        id: 'tx-${nextId++}',
        accountId: accountId,
        kind: kind,
        categoryId: categoryId,
        occurredAt: at,
        description: 'Entry',
        side: side,
        amount: php(minorUnits),
      ),
    );
  }

  setUp(() {
    transactions = FakeTransactionRepository();
    categories = FakeCategoryRepository();
    for (final category in [
      food(),
      salary(),
      const Category(
        id: transportId,
        type: CategoryType.expense,
        name: 'Transport',
        icon: 'ic_car',
        color: color,
        isHidden: false,
      ),
      const Category(
        id: billsId,
        type: CategoryType.expense,
        name: 'Bills',
        icon: 'ic_bill',
        color: color,
        isHidden: true,
      ),
    ]) {
      categories.categories[category.id] = category;
    }
  });

  group('GetIncomeExpenseReport', () {
    GetIncomeExpenseReport build() => GetIncomeExpenseReport(transactions, categories);

    test('a month is summed per Sunday-to-Saturday week', () async {
      add(salaryId, EntrySide.credit, 5000000, DateTime(2026, 12, 1));
      add(foodId, EntrySide.debit, 30000, DateTime(2026, 12, 5, 23, 59));
      add(foodId, EntrySide.debit, 20000, DateTime(2026, 12, 6), accountId: bankId);
      add(foodId, EntrySide.credit, 5000, DateTime(2026, 12, 7)); // refund
      add(salaryId, EntrySide.credit, 100000, DateTime(2026, 12, 31, 18));
      // Off-budget accounts count too (user, 2026-12-19).
      add(foodId, EntrySide.debit, 40000, DateTime(2026, 12, 8), accountId: savingsAssetId);
      add(foodId, EntrySide.debit, 60000, DateTime(2026, 12, 9), accountId: cardId);
      add(salaryId, EntrySide.credit, 7000, DateTime(2026, 12, 10), accountId: savingsAssetId);
      // Ignored: other months.
      add(foodId, EntrySide.debit, 99900, DateTime(2026, 11, 30, 23, 59));
      add(foodId, EntrySide.debit, 99900, DateTime(2027, 1, 1));

      final report = await build()(ReportPeriod.month, day: today, currency: currency);

      expect(report.buckets.map((bucket) => bucket.received), [php(5000000), php(7000), php(0), php(0), php(100000)]);
      expect(report.buckets.map((bucket) => bucket.spent), [php(30000), php(115000), php(0), php(0), php(0)]);
      expect(report.totalReceived, php(5107000));
      expect(report.totalSpent, php(145000));
      expect(report.isEmpty, isFalse);
    });

    test('opening balances and uncategorized entries are neither income nor expense', () async {
      transactions.transactions.add(
        Transaction(
          id: 'opening',
          accountId: walletId,
          kind: TransactionKind.openingBalance,
          occurredAt: DateTime(2026, 12, 7),
          description: 'Opening balance',
          side: EntrySide.credit,
          amount: php(100000),
        ),
      );

      final report = await build()(ReportPeriod.week, day: today, currency: currency);

      expect(report.buckets, hasLength(7));
      expect(report.isEmpty, isTrue);
    });

    test('paying a credit card does not count its purchases twice; no transfer counts', () async {
      final day = DateTime(2026, 12, 7);
      add(foodId, EntrySide.debit, 100000, day, accountId: cardId);
      add(billsId, EntrySide.debit, 100000, day, kind: TransactionKind.transfer); // the card payment
      add(salaryId, EntrySide.credit, 50000, day, kind: TransactionKind.transfer); // from savings

      final report = await build()(ReportPeriod.week, day: today, currency: currency);
      expect(report.totalSpent, php(100000));
      expect(report.totalReceived, php(0));

      final ranking = await GetMostSpentCategories(transactions, categories)(
        ReportPeriod.week,
        day: today,
        currency: currency,
      );
      expect(ranking.categories.map((category) => category.name), ['Food']);
    });

    test('a year is summed per month', () async {
      add(salaryId, EntrySide.credit, 1000, DateTime(2026, 1, 15));
      add(foodId, EntrySide.debit, 300, DateTime(2026, 12, 31, 23, 59));

      final report = await build()(ReportPeriod.year, day: today, currency: currency);

      expect(report.buckets.first.received, php(1000));
      expect(report.buckets.last.spent, php(300));
      expect(report.buckets.skip(1).take(10).every((bucket) => bucket.received.isZero && bucket.spent.isZero), isTrue);
    });
  });

  group('GetMostSpentCategories', () {
    GetMostSpentCategories build() => GetMostSpentCategories(transactions, categories);

    test('ranks expense categories by net spending with their shares', () async {
      add(foodId, EntrySide.debit, 60000, DateTime(2026, 12, 2));
      add(foodId, EntrySide.credit, 10000, DateTime(2026, 12, 3)); // refund
      add(transportId, EntrySide.debit, 30000, DateTime(2026, 12, 4), accountId: bankId);
      add(transportId, EntrySide.debit, 100000, DateTime(2026, 12, 5), accountId: cardId); // off-budget counts
      add(billsId, EntrySide.debit, 20000, DateTime(2026, 12, 9)); // hidden still counts
      add(salaryId, EntrySide.credit, 900000, DateTime(2026, 12, 1)); // income ignored

      final ranking = await build()(ReportPeriod.month, day: today, currency: currency);

      expect(ranking.categories.map((category) => category.name), ['Transport', 'Food', 'Bills']);
      expect(ranking.categories.map((category) => category.spent), [php(130000), php(50000), php(20000)]);
      expect(ranking.totalSpent, php(200000));
      expect(ranking.categories.map((category) => category.share), [
        Fixed.parse('0.65'),
        Fixed.parse('0.25'),
        Fixed.parse('0.1'),
      ]);
    });

    test('categories with nothing spent overall are left out; ties sort by name', () async {
      add(foodId, EntrySide.debit, 1000, DateTime(2026, 12, 7));
      add(foodId, EntrySide.credit, 1000, DateTime(2026, 12, 8)); // fully refunded
      add(transportId, EntrySide.debit, 500, DateTime(2026, 12, 7));
      add(billsId, EntrySide.debit, 500, DateTime(2026, 12, 7));
      add(foodId, EntrySide.debit, 99900, DateTime(2026, 12, 5)); // previous week

      final ranking = await build()(ReportPeriod.week, day: today, currency: currency);

      expect(ranking.categories.map((category) => category.name), ['Bills', 'Transport']);
      expect(ranking.totalSpent, php(1000));
    });

    test('nothing spent is an empty ranking', () async {
      final ranking = await build()(ReportPeriod.year, day: today, currency: currency);
      expect(ranking.isEmpty, isTrue);
      expect(ranking.totalSpent, php(0));
    });
  });
}
