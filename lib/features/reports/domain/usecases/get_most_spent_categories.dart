import 'package:money2/money2.dart';
import 'package:fundsy/features/accounts/domain/repositories/account_repository.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/domain/repositories/category_repository.dart';
import 'package:fundsy/features/reports/domain/entities/category_spending.dart';
import 'package:fundsy/features/reports/domain/entities/report_period.dart';
import 'package:fundsy/features/reports/domain/usecases/budget_entries.dart';
import 'package:fundsy/features/transactions/domain/repositories/transaction_repository.dart';

/// Expense categories ranked by what was spent in the week, month or year
/// containing [day]: debits − refunds on on-budget accounts (the budget
/// spent rule). Categories with nothing (or less than nothing) spent are
/// left out. Hidden categories still count: the money was spent.
class GetMostSpentCategories {
  const GetMostSpentCategories(this._accounts, this._transactions, this._categories);

  final AccountRepository _accounts;
  final TransactionRepository _transactions;
  final CategoryRepository _categories;

  Future<MostSpentCategories> call(ReportPeriod period, {required DateTime day, required Currency currency}) async {
    final range = ReportRange.containing(period, day);
    final entries = await loadBudgetEntries(
      range,
      accounts: _accounts,
      transactions: _transactions,
      categories: _categories,
    );

    final zero = Money.fromIntWithCurrency(0, currency);
    final spent = <String, Money>{};
    final categories = <String, Category>{};
    for (final (:transaction, :category) in entries) {
      if (category.type != CategoryType.expense) continue;
      categories[category.id] = category;
      spent[category.id] = (spent[category.id] ?? zero) - transaction.signedAmount;
    }

    final ranked = spent.entries.where((entry) => entry.value.isPositive).toList()
      ..sort((a, b) {
        final byAmount = b.value.compareTo(a.value);
        return byAmount != 0 ? byAmount : categories[a.key]!.name.compareTo(categories[b.key]!.name);
      });
    final total = ranked.fold(zero, (sum, entry) => sum + entry.value);

    return MostSpentCategories(
      range: range,
      totalSpent: total,
      categories: [
        for (final MapEntry(key: id, value: amount) in ranked)
          CategorySpending(
            categoryId: id,
            name: categories[id]!.name,
            icon: categories[id]!.icon,
            color: categories[id]!.color,
            spent: amount,
            share:
                Fixed.fromBigInt(amount.minorUnits, decimalDigits: 6) /
                Fixed.fromBigInt(total.minorUnits, decimalDigits: 6),
          ),
      ],
    );
  }
}
