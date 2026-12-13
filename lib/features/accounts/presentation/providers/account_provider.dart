import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/features/accounts/data/datasources/account_local_datasource.dart';
import 'package:fundsy/features/accounts/data/repositories/account_repository_impl.dart';
import 'package:fundsy/features/accounts/domain/entities/amortization.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/accounts/domain/entities/net_worth.dart';
import 'package:fundsy/features/accounts/domain/repositories/account_repository.dart';
import 'package:fundsy/features/accounts/domain/usecases/add_account.dart';
import 'package:fundsy/features/accounts/domain/usecases/close_account.dart';
import 'package:fundsy/features/accounts/domain/usecases/delete_account.dart';
import 'package:fundsy/features/accounts/domain/usecases/get_account.dart';
import 'package:fundsy/features/accounts/domain/usecases/get_accounts.dart';
import 'package:fundsy/features/accounts/domain/usecases/get_loan_amortization.dart';
import 'package:fundsy/features/accounts/domain/usecases/get_net_worth.dart';
import 'package:fundsy/features/accounts/domain/usecases/update_account.dart';
import 'package:fundsy/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:fundsy/core/providers/local_data.dart';

final accountRepositoryProvider = FutureProvider<AccountRepository>((ref) async {
  final currency = await ref.watch(currencyProvider.future);
  return AccountRepositoryImpl(AccountLocalDatasource(ref.watch(appDatabaseProvider)), currency);
});

/// Every account, open ones first, then by name. Reloads by itself after
/// every write to the financial tables (see [reloadOnChanges]).
final accountsProvider = FutureProvider<List<Account>>((ref) async {
  reloadOnChanges(ref, LocalTables.finance);
  final repository = await ref.watch(accountRepositoryProvider.future);
  return GetAccounts(repository)();
});

/// Net worth and its assets / liabilities split, for the Accounts tab's
/// first card. Reloads by itself after every write to the financial tables.
final netWorthProvider = FutureProvider<NetWorth>((ref) async {
  reloadOnChanges(ref, LocalTables.finance);
  final repository = await ref.watch(accountRepositoryProvider.future);
  return GetNetWorth(repository)(currency: await ref.watch(currencyProvider.future));
});

/// One account by id, or null when it doesn't exist.
final accountProvider = FutureProvider.autoDispose.family<Account?, String>((ref, id) async {
  reloadOnChanges(ref, LocalTables.finance);
  final repository = await ref.watch(accountRepositoryProvider.future);
  return GetAccount(repository)(id);
});

/// The payment schedule of a loan account, with the payments made so far.
final loanAmortizationProvider = FutureProvider.autoDispose.family<AmortizationSchedule?, String>((ref, id) async {
  reloadOnChanges(ref, LocalTables.finance);
  // Read here rather than through accountProvider, so a change refreshes this
  // in place instead of reloading it behind a spinner.
  final account = await GetAccount(await ref.watch(accountRepositoryProvider.future))(id);
  if (account is! LoanAccount) return null;
  return GetLoanAmortization(await ref.watch(transactionRepositoryProvider.future))(account);
});

final addAccountProvider = FutureProvider<AddAccount>(
  (ref) async => AddAccount(await ref.watch(accountRepositoryProvider.future)),
);

final updateAccountProvider = FutureProvider<UpdateAccount>(
  (ref) async => UpdateAccount(await ref.watch(accountRepositoryProvider.future)),
);

final closeAccountProvider = FutureProvider<CloseAccount>(
  (ref) async => CloseAccount(await ref.watch(accountRepositoryProvider.future)),
);

final deleteAccountProvider = FutureProvider<DeleteAccount>(
  (ref) async => DeleteAccount(await ref.watch(accountRepositoryProvider.future)),
);
