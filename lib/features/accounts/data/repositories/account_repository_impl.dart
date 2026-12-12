import 'package:fundsy/core/database/db_codecs.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/features/accounts/data/datasources/account_local_datasource.dart';
import 'package:fundsy/features/accounts/data/models/models.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/accounts/domain/repositories/account_repository.dart';

class AccountRepositoryImpl implements AccountRepository {
  /// [_currency] is the app-wide currency setting; stored minor units are
  /// read as Money in this currency.
  const AccountRepositoryImpl(this._localDataSource, this._currency);

  final AccountLocalDatasource _localDataSource;
  final Currency _currency;

  @override
  Future<List<Account>> getAll() async {
    final models = await _localDataSource.getAll();
    return models.map((model) => model.toEntity(_currency)).toList(growable: false);
  }

  @override
  Future<Account?> getById(String id) async {
    final model = await _localDataSource.getById(DbCodecs.encodeId(id));
    return model?.toEntity(_currency);
  }

  @override
  Future<void> add(Account account, {Money? openingBalance, DateTime? openingDate}) async {
    await _localDataSource.insert(
      AccountModel.fromEntity(account),
      openingBalance: DbCodecs.encodeMoneyOrNull(openingBalance) ?? 0,
      openingAt: DbCodecs.encodeLocalDateTime(openingDate ?? DateTime.now()),
    );
  }

  @override
  Future<void> update(Account account) async {
    final updated = await _localDataSource.update(AccountModel.fromEntity(account));
    if (!updated) throw StateError('Account not found: ${account.id}');
  }

  @override
  Future<void> close(String id, bool value) async {
    final success = await _localDataSource.close(DbCodecs.encodeId(id), DbCodecs.encodeBool(value));
    if (!success) throw StateError('Account not found: $id');
  }

  @override
  Future<void> delete(String id) async {
    final deleted = await _localDataSource.delete(DbCodecs.encodeId(id));
    if (!deleted) throw StateError('Account not found: $id');
  }
}
