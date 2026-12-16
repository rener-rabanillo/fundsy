import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/home/domain/usecases/get_home_summary.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/fixtures.dart';

void main() {
  late FakeAccountRepository accounts;
  late FakeTransactionRepository transactions;
  late FakeCategoryRepository categories;
  late GetHomeSummary getHomeSummary;
  final december = YearMonth(2026, 12);
  var nextId = 0;

  Transaction entry({
    required String accountId,
    String? categoryId,
    TransactionKind kind = TransactionKind.standard,
    required DateTime at,
    required EntrySide side,
    required int minorUnits,
  }) => Transaction(
    id: 'tx-${nextId++}',
    accountId: accountId,
    categoryId: categoryId,
    kind: kind,
    occurredAt: at,
    description: 'Entry',
    side: side,
    amount: php(minorUnits),
  );

  setUp(() {
    accounts = FakeAccountRepository();
    transactions = FakeTransactionRepository();
    categories = FakeCategoryRepository();
    getHomeSummary = GetHomeSummary(accounts, transactions, categories);

    for (final category in [food(), salary()]) {
      categories.categories[category.id] = category;
    }
    accounts.accounts
      ..[walletId] = CashAccount(id: walletId, name: 'Wallet', icon: 'ic_wallet', color: color, balance: php(100000))
      ..[cardId] = CreditAccount(
        id: cardId,
        name: 'Card',
        icon: 'ic_creditcard',
        color: color,
        balance: php(-25000),
        creditLimit: php(5000000),
        statementDay: 15,
        paymentGracePeriod: 21,
      )
      ..[savingsAssetId] = CashAccount(
        id: savingsAssetId,
        type: AccountType.asset,
        name: 'Time deposit',
        icon: 'ic_savings',
        color: color,
        balance: php(50000000),
      );
  });

  test('total balance sums on-budget (cash) accounts only', () async {
    final summary = await getHomeSummary(month: december, currency: currency);

    // 1,000.00 wallet; the card and the asset are off-budget.
    expect(summary.totalBalance, php(100000));
    expect(summary.received, php(0));
    expect(summary.spent, php(0));
    expect(summary.saved, php(0));
  });

  test('received, spent and saved count categorized on-budget entries in the month', () async {
    transactions.transactions.addAll([
      // Counted.
      entry(
        accountId: walletId,
        categoryId: salaryId,
        at: DateTime(2026, 12),
        side: EntrySide.credit,
        minorUnits: 5000000,
      ),
      entry(
        accountId: walletId,
        categoryId: foodId,
        at: DateTime(2026, 12, 5),
        side: EntrySide.debit,
        minorUnits: 120000,
      ),
      entry(
        accountId: walletId,
        categoryId: foodId,
        at: DateTime(2026, 12, 6),
        side: EntrySide.debit,
        minorUnits: 30000,
      ),
      // A refund lowers spending.
      entry(
        accountId: walletId,
        categoryId: foodId,
        at: DateTime(2026, 12, 7),
        side: EntrySide.credit,
        minorUnits: 20000,
      ),
      // Ignored: opening balance and on-budget transfer are uncategorized.
      entry(
        accountId: walletId,
        kind: TransactionKind.openingBalance,
        at: DateTime(2026, 12, 2),
        side: EntrySide.credit,
        minorUnits: 999900,
      ),
      entry(
        accountId: walletId,
        kind: TransactionKind.transfer,
        at: DateTime(2026, 12, 3),
        side: EntrySide.debit,
        minorUnits: 10000,
      ),
      // Ignored: off-budget accounts (credit cards included).
      entry(accountId: cardId, categoryId: foodId, at: DateTime(2026, 12, 9), side: EntrySide.debit, minorUnits: 45000),
      entry(
        accountId: savingsAssetId,
        categoryId: foodId,
        at: DateTime(2026, 12, 8),
        side: EntrySide.debit,
        minorUnits: 70000,
      ),
      // Ignored: outside December (the end bound is exclusive).
      entry(
        accountId: walletId,
        categoryId: salaryId,
        at: DateTime(2026, 11, 30, 23, 59),
        side: EntrySide.credit,
        minorUnits: 400000,
      ),
      entry(accountId: walletId, categoryId: foodId, at: DateTime(2027, 1), side: EntrySide.debit, minorUnits: 50000),
    ]);

    final summary = await getHomeSummary(month: december, currency: currency);

    expect(summary.month, december);
    expect(summary.received, php(5000000)); // 50,000.00
    expect(summary.spent, php(130000)); // 1,200.00 + 300.00 - 200.00
    expect(summary.saved, php(4870000)); // 50,000.00 - 1,300.00
  });

  test('a categorized transfer leg to an off-budget account counts as spending', () async {
    transactions.transactions.add(
      entry(
        accountId: walletId,
        categoryId: foodId,
        kind: TransactionKind.transfer,
        at: DateTime(2026, 12, 10),
        side: EntrySide.debit,
        minorUnits: 15000,
      ),
    );

    final summary = await getHomeSummary(month: december, currency: currency);

    expect(summary.spent, php(15000));
    expect(summary.saved, php(-15000));
  });
}
