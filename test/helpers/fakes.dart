import 'package:money2/money2.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/accounts/domain/repositories/account_repository.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/domain/repositories/category_repository.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transfer.dart';
import 'package:fundsy/features/transactions/domain/repositories/transaction_repository.dart';

/// In-memory AccountRepository for use case tests.
class FakeAccountRepository implements AccountRepository {
  final Map<String, Account> accounts = {};
  final Map<String, Money?> openingBalances = {};
  final List<String> calls = [];

  @override
  Future<List<Account>> getAll() async => accounts.values.toList();

  @override
  Future<Account?> getById(String id) async => accounts[id];

  @override
  Future<void> add(Account account, {Money? openingBalance, DateTime? openingDate}) async {
    calls.add('add');
    accounts[account.id] = account;
    openingBalances[account.id] = openingBalance;
  }

  @override
  Future<void> update(Account account) async {
    calls.add('update');
    accounts[account.id] = account;
  }

  @override
  Future<void> close(String id, bool value) async => calls.add('close');

  @override
  Future<void> delete(String id) async => calls.add('delete');
}

/// In-memory CategoryRepository for use case tests.
class FakeCategoryRepository implements CategoryRepository {
  final Map<String, Category> categories = {};
  final List<String> calls = [];

  @override
  Future<List<Category>> getAll() async => categories.values.toList();

  @override
  Future<Category?> getById(String id) async => categories[id];

  @override
  Future<void> add(Category category) async {
    calls.add('add');
    categories[category.id] = category;
  }

  /// The default list version this "device" has seeded.
  int seededDefaultsVersion = 0;

  /// The ids of categories the user has edited (never restyled).
  final Set<String> edited = {};

  @override
  Future<void> addMissing(List<Category> seeds, {int? defaultsVersion}) async {
    calls.add('addMissing');
    for (final category in seeds) {
      categories.putIfAbsent(category.id, () => category);
    }
    if (defaultsVersion != null) seededDefaultsVersion = defaultsVersion;
  }

  @override
  Future<int> defaultsVersion() async => seededDefaultsVersion;

  @override
  Future<void> restyleUntouched(List<Category> restyled) async {
    calls.add('restyleUntouched');
    for (final category in restyled) {
      final stored = categories[category.id];
      if (stored == null || edited.contains(category.id)) continue;
      categories[category.id] = Category(
        id: stored.id,
        type: stored.type,
        name: stored.name,
        icon: category.icon,
        color: category.color,
        isHidden: stored.isHidden,
      );
    }
  }

  @override
  Future<void> update(Category category) async {
    calls.add('update');
    categories[category.id] = category;
  }

  @override
  Future<void> hide(String id, bool value) async => calls.add('hide');

  /// Returned by [countTransactions].
  int transactionCount = 0;

  @override
  Future<int> countTransactions(String id) async => transactionCount;

  @override
  Future<void> delete(String id) async {
    calls.add('delete');
  }
}

/// In-memory TransactionRepository for use case tests. Transfers can be
/// read but not written: add the [Transfer] to [transfers] and its two legs
/// to [transactions].
class FakeTransactionRepository implements TransactionRepository {
  final List<Transaction> transactions = [];
  final List<Transfer> transfers = [];

  /// Applies the `from` (inclusive) and `to` (exclusive) filters like the
  /// real repository, newest first.
  @override
  Future<List<Transaction>> getAll({String? accountId, String? categoryId, DateTime? from, DateTime? to}) async =>
      transactions
          .where((transaction) => accountId == null || transaction.accountId == accountId)
          .where((transaction) => categoryId == null || transaction.categoryId == categoryId)
          .where((transaction) => from == null || !transaction.occurredAt.isBefore(from))
          .where((transaction) => to == null || transaction.occurredAt.isBefore(to))
          .toList()
        ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));

  @override
  Future<Transaction?> getById(String id) async =>
      transactions.where((transaction) => transaction.id == id).firstOrNull;

  @override
  Future<void> add(Transaction transaction) async => transactions.add(transaction);

  @override
  Future<void> addAll(List<Transaction> transactions) async => this.transactions.addAll(transactions);

  @override
  Future<Set<String>> findImportFingerprints(Iterable<String> fingerprints) async {
    final stored = transactions.map((transaction) => transaction.importFingerprint).nonNulls.toSet();
    return fingerprints.where(stored.contains).toSet();
  }

  @override
  Future<bool> addAutomated(Transaction transaction) async {
    final fingerprint = transaction.automation!.fingerprint;
    if (transactions.any((existing) => existing.automation?.fingerprint == fingerprint)) return false;
    transactions.add(transaction);
    return true;
  }

  @override
  Future<void> update(Transaction transaction) async {
    transactions.removeWhere((existing) => existing.id == transaction.id);
    transactions.add(transaction);
  }

  @override
  Future<void> delete(String id) async => transactions.removeWhere((transaction) => transaction.id == id);

  @override
  Future<List<Transfer>> getTransfers({DateTime? from, DateTime? to}) async =>
      transfers
          .where((transfer) => from == null || !transfer.occurredAt.isBefore(from))
          .where((transfer) => to == null || transfer.occurredAt.isBefore(to))
          .toList()
        ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));

  @override
  Future<Transfer?> getTransfer(String id) async => transfers.where((transfer) => transfer.id == id).firstOrNull;

  @override
  Future<Transfer?> getTransferByTransactionId(String transactionId) async => transfers
      .where(
        (transfer) =>
            transfer.sourceTransactionId == transactionId || transfer.destinationTransactionId == transactionId,
      )
      .firstOrNull;

  @override
  Future<void> addTransfer(Transfer transfer) => throw UnimplementedError();

  @override
  Future<void> updateTransfer(Transfer transfer) => throw UnimplementedError();

  @override
  Future<void> deleteTransfer(String id) => throw UnimplementedError();
}
