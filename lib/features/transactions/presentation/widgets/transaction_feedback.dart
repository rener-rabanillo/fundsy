import 'package:material_ui/material_ui.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';
import 'package:fundsy/l10n/error_messages.dart';
import 'package:fundsy/l10n/l10n.dart';

/// A user-facing message for an error thrown by a transaction use case.
String transactionErrorMessage(BuildContext context, Object error) =>
    appErrorMessage(context, error, notFound: context.l10n.errorTransactionNotFound);

/// The accounts an entry posts to.
Set<String> accountIdsOf(TransactionEntry? entry) => switch (entry) {
  SingleEntry(:final transaction) => {transaction.accountId},
  TransferEntry(:final transfer) => {transfer.sourceAccountId, transfer.destinationAccountId},
  null => const {},
};
