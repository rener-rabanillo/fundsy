import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/features/accounts/presentation/providers/account_provider.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/home/domain/entities/home_summary.dart';
import 'package:fundsy/features/home/domain/usecases/get_home_summary.dart';
import 'package:fundsy/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:fundsy/core/providers/local_data.dart';

/// The balance card for the current month. Reloads by itself after local
/// writes (`reloadOnChanges`).
final homeSummaryProvider = FutureProvider.autoDispose<HomeSummary>((ref) async {
  reloadOnChanges(ref, LocalTables.finance);
  final getHomeSummary = GetHomeSummary(
    await ref.watch(accountRepositoryProvider.future),
    await ref.watch(transactionRepositoryProvider.future),
    ref.watch(categoryRepositoryProvider),
  );
  return getHomeSummary(
    month: YearMonth.fromDateTime(DateTime.now()),
    currency: await ref.watch(currencyProvider.future),
  );
});
