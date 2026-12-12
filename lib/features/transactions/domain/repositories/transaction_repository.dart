import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transfer.dart';

abstract interface class TransactionRepository {
  /// Newest first. [from] is inclusive and [to] is exclusive (local time).
  Future<List<Transaction>> getAll({String? accountId, String? categoryId, DateTime? from, DateTime? to});

  /// Returns null when no transaction has [id].
  Future<Transaction?> getById(String id);

  Future<void> add(Transaction transaction);

  /// Inserts every transaction in one database transaction: all are saved,
  /// or none are.
  Future<void> addAll(List<Transaction> transactions);

  /// The statement-row fingerprints among [fingerprints] that are already
  /// stored (see `Transaction.importFingerprint`).
  Future<Set<String>> findImportFingerprints(Iterable<String> fingerprints);

  /// Inserts a transaction created by an automation rule. Skipped (returns
  /// false) when one with the same automation fingerprint already exists.
  Future<bool> addAutomated(Transaction transaction);

  /// The kind and automation details can't change. Transfer legs are rejected.
  Future<void> update(Transaction transaction);

  /// Transfer legs are rejected: delete the transfer instead.
  Future<void> delete(String id);

  /// Transfers whose legs fall in the range, newest first. [from] is
  /// inclusive and [to] is exclusive (local time).
  Future<List<Transfer>> getTransfers({DateTime? from, DateTime? to});

  Future<Transfer?> getTransfer(String id);

  /// The transfer that [transactionId] is a leg of, if any.
  Future<Transfer?> getTransferByTransactionId(String transactionId);

  Future<void> addTransfer(Transfer transfer);

  Future<void> updateTransfer(Transfer transfer);

  /// Deletes the transfer and both legs.
  Future<void> deleteTransfer(String id);
}
