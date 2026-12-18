import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/features/accounts/presentation/providers/account_provider.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/statement_import/data/datasources/statement_file_reader.dart';
import 'package:fundsy/features/statement_import/domain/entities/statement_preview.dart';
import 'package:fundsy/features/statement_import/domain/usecases/import_statement.dart';
import 'package:fundsy/features/statement_import/domain/usecases/preview_statement.dart';
import 'package:fundsy/features/transactions/domain/validators/transaction_validator.dart';
import 'package:fundsy/features/transactions/presentation/providers/transaction_providers.dart';

final previewStatementProvider = FutureProvider<PreviewStatement>(
  (ref) async => PreviewStatement(
    const StatementFileReader(),
    ref.watch(categoryRepositoryProvider),
    await ref.watch(transactionRepositoryProvider.future),
    await ref.watch(currencyProvider.future),
  ),
);

final importStatementProvider = FutureProvider<ImportStatement>((ref) async {
  // Rows without a category go to Miscellaneous or Other Income, added here.
  await ref.watch(defaultCategoriesProvider.future);
  final categories = ref.watch(categoryRepositoryProvider);
  return ImportStatement(
    await ref.watch(transactionRepositoryProvider.future),
    categories,
    TransactionValidator(await ref.watch(accountRepositoryProvider.future), categories),
  );
});

/// A validated statement waiting for the user to review and confirm.
typedef PendingStatement = ({String accountId, StatementPreview preview});

/// Holds the statement between the upload sheet and the review screen.
class PendingStatementController extends Notifier<PendingStatement?> {
  @override
  PendingStatement? build() => null;

  void set(String accountId, StatementPreview preview) => state = (accountId: accountId, preview: preview);

  void clear() => state = null;
}

final pendingStatementProvider = NotifierProvider<PendingStatementController, PendingStatement?>(
  PendingStatementController.new,
);
