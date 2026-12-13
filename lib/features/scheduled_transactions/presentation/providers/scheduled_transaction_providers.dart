import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/features/accounts/presentation/providers/account_provider.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/scheduled_transactions/data/datasources/scheduled_transaction_local_datasource.dart';
import 'package:fundsy/features/scheduled_transactions/data/repositories/scheduled_transaction_repository_impl.dart';
import 'package:fundsy/features/scheduled_transactions/domain/entities/scheduled_transaction.dart';
import 'package:fundsy/features/scheduled_transactions/domain/entities/upcoming_transaction.dart';
import 'package:fundsy/features/scheduled_transactions/domain/repositories/scheduled_transaction_repository.dart';
import 'package:fundsy/features/scheduled_transactions/domain/usecases/add_scheduled_transaction.dart';
import 'package:fundsy/features/scheduled_transactions/domain/usecases/delete_scheduled_transaction.dart';
import 'package:fundsy/features/scheduled_transactions/domain/usecases/get_scheduled_transaction.dart';
import 'package:fundsy/features/scheduled_transactions/domain/usecases/get_upcoming_transactions.dart';
import 'package:fundsy/features/scheduled_transactions/domain/usecases/update_scheduled_transaction.dart';
import 'package:fundsy/features/scheduled_transactions/domain/validators/scheduled_transaction_validator.dart';
import 'package:fundsy/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:fundsy/core/providers/local_data.dart';

final scheduledTransactionRepositoryProvider = FutureProvider<ScheduledTransactionRepository>((ref) async {
  final currency = await ref.watch(currencyProvider.future);
  return ScheduledTransactionRepositoryImpl(
    ScheduledTransactionLocalDatasource(ref.watch(appDatabaseProvider)),
    currency,
  );
});

/// One schedule by id (also finished ones), or null when it doesn't exist.
final scheduledTransactionProvider = FutureProvider.autoDispose.family<ScheduledTransaction?, String>((ref, id) async {
  reloadOnChanges(ref, LocalTables.finance);
  return GetScheduledTransaction(await ref.watch(scheduledTransactionRepositoryProvider.future))(id);
});

final _getUpcomingProvider = FutureProvider<GetUpcomingTransactions>(
  (ref) async => GetUpcomingTransactions(
    await ref.watch(scheduledTransactionRepositoryProvider.future),
    await ref.watch(accountRepositoryProvider.future),
    await ref.watch(transactionRepositoryProvider.future),
    await ref.watch(currencyProvider.future),
  ),
);

/// Home's UPCOMING list and `/scheduled-transactions`, soonest first.
/// Reloads by itself after local writes (`reloadOnChanges`), and the
/// automation controller refreshes it after every run (it depends on the
/// clock too).
final upcomingTransactionsProvider = FutureProvider.autoDispose<List<UpcomingTransaction>>((ref) async {
  reloadOnChanges(ref, LocalTables.finance);
  return (await ref.watch(_getUpcomingProvider.future))(DateTime.now());
});

/// `/scheduled-transactions/:id`: a schedule or an account's next interest.
final upcomingTransactionProvider = FutureProvider.autoDispose.family<UpcomingTransaction?, String>((ref, id) async {
  reloadOnChanges(ref, LocalTables.finance);
  return (await ref.watch(_getUpcomingProvider.future)).byId(id, DateTime.now());
});

final _validatorProvider = FutureProvider<ScheduledTransactionValidator>(
  (ref) async => ScheduledTransactionValidator(
    await ref.watch(accountRepositoryProvider.future),
    ref.watch(categoryRepositoryProvider),
  ),
);

final addScheduledTransactionProvider = FutureProvider<AddScheduledTransaction>(
  (ref) async => AddScheduledTransaction(
    await ref.watch(scheduledTransactionRepositoryProvider.future),
    await ref.watch(_validatorProvider.future),
  ),
);

final updateScheduledTransactionProvider = FutureProvider<UpdateScheduledTransaction>(
  (ref) async => UpdateScheduledTransaction(
    await ref.watch(scheduledTransactionRepositoryProvider.future),
    await ref.watch(_validatorProvider.future),
  ),
);

final deleteScheduledTransactionProvider = FutureProvider<DeleteScheduledTransaction>(
  (ref) async => DeleteScheduledTransaction(await ref.watch(scheduledTransactionRepositoryProvider.future)),
);
