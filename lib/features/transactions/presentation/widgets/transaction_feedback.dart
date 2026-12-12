import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/features/accounts/presentation/providers/account_provider.dart';
import 'package:fundsy/features/calendar/presentation/providers/calendar_providers.dart';
import 'package:fundsy/features/home/presentation/providers/home_providers.dart';
import 'package:fundsy/features/plan/presentation/providers/plan_providers.dart';
import 'package:fundsy/features/scheduled_transactions/presentation/providers/scheduled_transaction_providers.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';
import 'package:fundsy/features/transactions/presentation/providers/transaction_providers.dart';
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

/// The transaction IDs an entry is made of (both legs for a transfer).
Set<String> transactionIdsOf(TransactionEntry? entry) => switch (entry) {
  SingleEntry(:final transaction) => {transaction.id},
  TransferEntry(:final transfer) => {transfer.sourceTransactionId, transfer.destinationTransactionId},
  null => const {},
};

/// Refreshes everything a transaction write can change: the transactions
/// list, the touched accounts (balances, their transaction lists, loan
/// schedules), the entry itself, the Home balance card, the calendar, and
/// the Plan tab (money bag and budget spending), and the upcoming list.
/// Also requests an automation run (through `invalidatePlanData`).
void invalidateTransactionData(
  WidgetRef ref, {
  required Iterable<String> accountIds,
  Iterable<String> transactionIds = const [],
}) {
  ref
    ..invalidate(transactionEntriesProvider)
    ..invalidate(accountsProvider)
    ..invalidate(homeSummaryProvider)
    ..invalidate(monthActivityProvider)
    ..invalidate(upcomingTransactionsProvider);
  invalidatePlanData(ref);
  for (final id in accountIds) {
    ref
      ..invalidate(accountProvider(id))
      ..invalidate(accountTransactionsProvider(id))
      ..invalidate(loanAmortizationProvider(id));
  }
  for (final id in transactionIds) {
    ref
      ..invalidate(transactionProvider(id))
      ..invalidate(transactionEntryProvider(id));
  }
}
