import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';
import 'package:fundsy/features/transactions/domain/repositories/transaction_repository.dart';

/// Every transaction across all accounts, with each transfer's two legs
/// merged into one [TransferEntry], then filtered and sorted.
class GetTransactionEntries {
  const GetTransactionEntries(this._repository);

  final TransactionRepository _repository;

  Future<List<TransactionEntry>> call({
    TransactionFilter filter = const TransactionFilter(),
    TransactionSort sort = TransactionSort.newestFirst,
  }) async {
    final from = filter.from;
    final to = filter.to;
    if (from != null && to != null && !from.isBefore(to)) {
      throw ArgumentError('The start date must be on or before the end date.', 'filter');
    }

    final transactions = await _repository.getAll(from: from, to: to);
    final transfers = await _repository.getTransfers(from: from, to: to);
    final transferByLeg = {
      for (final transfer in transfers) ...{
        transfer.sourceTransactionId: transfer,
        transfer.destinationTransactionId: transfer,
      },
    };

    final seenTransfers = <String>{};
    final entries = <TransactionEntry>[];
    for (final transaction in transactions) {
      if (transaction.kind != TransactionKind.transfer) {
        entries.add(SingleEntry(transaction));
        continue;
      }
      final transfer = transferByLeg[transaction.id];
      if (transfer == null) {
        // A leg without its transfer row shouldn't exist; show it on its own
        // rather than hide money from the user.
        entries.add(SingleEntry(transaction));
      } else if (seenTransfers.add(transfer.id)) {
        entries.add(TransferEntry(transfer));
      }
    }

    return entries.where(filter.matches).toList()..sort(sort.compare);
  }
}
