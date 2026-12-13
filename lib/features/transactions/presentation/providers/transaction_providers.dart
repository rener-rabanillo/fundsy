import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/features/accounts/presentation/providers/account_provider.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/transactions/data/datasources/transaction_local_datasource.dart';
import 'package:fundsy/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';
import 'package:fundsy/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:fundsy/features/transactions/domain/usecases/add_transaction.dart';
import 'package:fundsy/features/transactions/domain/usecases/add_transfer.dart';
import 'package:fundsy/features/transactions/domain/usecases/delete_transaction.dart';
import 'package:fundsy/features/transactions/domain/usecases/delete_transfer.dart';
import 'package:fundsy/features/transactions/domain/usecases/get_transaction.dart';
import 'package:fundsy/features/transactions/domain/usecases/get_transaction_entries.dart';
import 'package:fundsy/features/transactions/domain/usecases/get_transaction_entry.dart';
import 'package:fundsy/features/transactions/domain/usecases/get_transactions.dart';
import 'package:fundsy/features/transactions/domain/usecases/update_transaction.dart';
import 'package:fundsy/features/transactions/domain/usecases/update_transfer.dart';
import 'package:fundsy/features/transactions/domain/validators/transaction_validator.dart';
import 'package:fundsy/core/providers/local_data.dart';

final transactionRepositoryProvider = FutureProvider<TransactionRepository>((ref) async {
  final currency = await ref.watch(currencyProvider.future);
  return TransactionRepositoryImpl(TransactionLocalDatasource(ref.watch(appDatabaseProvider)), currency);
});

/// One transaction by id, or null when it doesn't exist.
final transactionProvider = FutureProvider.autoDispose.family<Transaction?, String>((ref, id) async {
  reloadOnChanges(ref, LocalTables.finance);
  final repository = await ref.watch(transactionRepositoryProvider.future);
  return GetTransaction(repository)(id);
});

/// One account's transactions, newest first. Transfer legs stay separate, so
/// each shows as this account's inflow or outflow. Reloads by itself after
/// local writes (`reloadOnChanges`).
final accountTransactionsProvider = FutureProvider.autoDispose.family<List<Transaction>, String>((
  ref,
  accountId,
) async {
  reloadOnChanges(ref, LocalTables.finance);
  final repository = await ref.watch(transactionRepositoryProvider.future);
  return GetTransactions(repository)(accountId: accountId);
});

/// The entry a transaction id belongs to (the whole transfer for a transfer
/// leg), or null when it doesn't exist.
final transactionEntryProvider = FutureProvider.autoDispose.family<TransactionEntry?, String>((ref, id) async {
  reloadOnChanges(ref, LocalTables.finance);
  final repository = await ref.watch(transactionRepositoryProvider.future);
  return GetTransactionEntry(repository)(id);
});

/// The Transactions tab's filter. Kept while the app runs.
class TransactionFilterController extends Notifier<TransactionFilter> {
  @override
  TransactionFilter build() => const TransactionFilter();

  void set(TransactionFilter filter) => state = filter;

  void clear() => state = const TransactionFilter();
}

final transactionFilterProvider = NotifierProvider<TransactionFilterController, TransactionFilter>(
  TransactionFilterController.new,
);

class TransactionSortController extends Notifier<TransactionSort> {
  @override
  TransactionSort build() => TransactionSort.newestFirst;

  void set(TransactionSort sort) => state = sort;
}

final transactionSortProvider = NotifierProvider<TransactionSortController, TransactionSort>(
  TransactionSortController.new,
);

/// Every account's transactions with transfers merged, after the tab's
/// filter and sort. Reloads by itself after local writes (`reloadOnChanges`).
final transactionEntriesProvider = FutureProvider<List<TransactionEntry>>((ref) async {
  reloadOnChanges(ref, LocalTables.finance);
  final repository = await ref.watch(transactionRepositoryProvider.future);
  return GetTransactionEntries(repository)(
    filter: ref.watch(transactionFilterProvider),
    sort: ref.watch(transactionSortProvider),
  );
});

final _transactionValidatorProvider = FutureProvider<TransactionValidator>(
  (ref) async =>
      TransactionValidator(await ref.watch(accountRepositoryProvider.future), ref.watch(categoryRepositoryProvider)),
);

final addTransactionProvider = FutureProvider<AddTransaction>(
  (ref) async => AddTransaction(
    await ref.watch(transactionRepositoryProvider.future),
    await ref.watch(_transactionValidatorProvider.future),
  ),
);

final updateTransactionProvider = FutureProvider<UpdateTransaction>(
  (ref) async => UpdateTransaction(
    await ref.watch(transactionRepositoryProvider.future),
    await ref.watch(_transactionValidatorProvider.future),
  ),
);

final deleteTransactionProvider = FutureProvider<DeleteTransaction>(
  (ref) async => DeleteTransaction(await ref.watch(transactionRepositoryProvider.future)),
);

final addTransferProvider = FutureProvider<AddTransfer>(
  (ref) async => AddTransfer(
    await ref.watch(transactionRepositoryProvider.future),
    await ref.watch(_transactionValidatorProvider.future),
  ),
);

final updateTransferProvider = FutureProvider<UpdateTransfer>(
  (ref) async => UpdateTransfer(
    await ref.watch(transactionRepositoryProvider.future),
    await ref.watch(_transactionValidatorProvider.future),
  ),
);

final deleteTransferProvider = FutureProvider<DeleteTransfer>(
  (ref) async => DeleteTransfer(await ref.watch(transactionRepositoryProvider.future)),
);
