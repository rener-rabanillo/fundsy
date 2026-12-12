import 'package:money2/money2.dart';
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/features/transactions/data/datasources/transaction_local_datasource.dart';
import 'package:fundsy/features/transactions/data/models/transaction_model.dart';
import 'package:fundsy/features/transactions/data/models/transfer_model.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transfer.dart';
import 'package:fundsy/features/transactions/domain/repositories/transaction_repository.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  /// [_currency] is the app-wide currency setting; stored minor units are
  /// read as Money in this currency.
  const TransactionRepositoryImpl(this._localDataSource, this._currency);

  final TransactionLocalDatasource _localDataSource;
  final Currency _currency;

  @override
  Future<List<Transaction>> getAll({String? accountId, String? categoryId, DateTime? from, DateTime? to}) async {
    final models = await _localDataSource.getAll(
      accountId: DbCodecs.encodeIdOrNull(accountId),
      categoryId: DbCodecs.encodeIdOrNull(categoryId),
      from: from == null ? null : DbCodecs.encodeLocalDateTime(from),
      to: to == null ? null : DbCodecs.encodeLocalDateTime(to),
    );
    return models.map((model) => model.toEntity(_currency)).toList(growable: false);
  }

  @override
  Future<Transaction?> getById(String id) async {
    final model = await _localDataSource.getById(DbCodecs.encodeId(id));
    return model?.toEntity(_currency);
  }

  @override
  Future<void> add(Transaction transaction) => _localDataSource.insert(TransactionModel.fromEntity(transaction));

  @override
  Future<void> addAll(List<Transaction> transactions) =>
      _localDataSource.insertAll(transactions.map(TransactionModel.fromEntity).toList(growable: false));

  @override
  Future<Set<String>> findImportFingerprints(Iterable<String> fingerprints) =>
      _localDataSource.findImportFingerprints(fingerprints.toSet().toList(growable: false));

  @override
  Future<bool> addAutomated(Transaction transaction) {
    if (transaction.automation == null) throw ArgumentError('Not an automated transaction.', 'transaction');
    return _localDataSource.insertAutomated(TransactionModel.fromEntity(transaction));
  }

  @override
  Future<void> update(Transaction transaction) async {
    final updated = await _localDataSource.update(TransactionModel.fromEntity(transaction));
    if (!updated) throw StateError('Transaction not found: ${transaction.id}');
  }

  @override
  Future<void> delete(String id) async {
    final deleted = await _localDataSource.delete(DbCodecs.encodeId(id));
    if (!deleted) throw StateError('Transaction not found: $id');
  }

  @override
  Future<List<Transfer>> getTransfers({DateTime? from, DateTime? to}) async {
    final models = await _localDataSource.getTransfers(
      from: from == null ? null : DbCodecs.encodeLocalDateTime(from),
      to: to == null ? null : DbCodecs.encodeLocalDateTime(to),
    );
    return models.map((model) => model.toEntity(_currency)).toList(growable: false);
  }

  @override
  Future<Transfer?> getTransfer(String id) async {
    final model = await _localDataSource.getTransfer(DbCodecs.encodeId(id));
    return model?.toEntity(_currency);
  }

  @override
  Future<Transfer?> getTransferByTransactionId(String transactionId) async {
    final model = await _localDataSource.getTransferByTransactionId(DbCodecs.encodeId(transactionId));
    return model?.toEntity(_currency);
  }

  @override
  Future<void> addTransfer(Transfer transfer) => _localDataSource.insertTransfer(TransferModel.fromEntity(transfer));

  @override
  Future<void> updateTransfer(Transfer transfer) async {
    final updated = await _localDataSource.updateTransfer(TransferModel.fromEntity(transfer));
    if (!updated) throw StateError('Transfer not found: ${transfer.id}');
  }

  @override
  Future<void> deleteTransfer(String id) async {
    final deleted = await _localDataSource.deleteTransfer(DbCodecs.encodeId(id));
    if (!deleted) throw StateError('Transfer not found: $id');
  }
}
