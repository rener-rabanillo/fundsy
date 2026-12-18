import 'package:fundsy/core/database/db_codecs.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/features/plan/data/datasources/plan_local_datasource.dart';
import 'package:fundsy/features/plan/data/models/fund_location_model.dart';
import 'package:fundsy/features/plan/domain/entities/fund_location.dart';
import 'package:fundsy/features/plan/domain/repositories/plan_repository.dart';

class PlanRepositoryImpl implements PlanRepository {
  /// [_currency] is the app-wide currency setting; stored minor units are
  /// read as Money in this currency.
  const PlanRepositoryImpl(this._localDataSource, this._currency);

  final PlanLocalDatasource _localDataSource;
  final Currency _currency;

  @override
  Future<Money> getMoneyBag() async => DbCodecs.decodeMoney(await _localDataSource.getMoneyBag(), _currency);

  @override
  Future<void> moveFunds({required FundLocation from, required FundLocation to, required Money amount}) =>
      _localDataSource.moveFunds(
        FundLocationModel.fromEntity(from),
        FundLocationModel.fromEntity(to),
        DbCodecs.encodeMoney(amount),
      );

  @override
  Future<void> createBudget({required String categoryId, required YearMonth month, required Money amount}) =>
      _localDataSource.createBudget(
        DbCodecs.encodeId(categoryId),
        DbCodecs.encodeMonth(month),
        DbCodecs.encodeMoney(amount),
      );

  @override
  Future<Money> removeBudget(String categoryId, YearMonth month) async {
    final returned = await _localDataSource.removeBudget(DbCodecs.encodeId(categoryId), DbCodecs.encodeMonth(month));
    if (returned == null) throw StateError('Budget not found: $categoryId');
    return DbCodecs.decodeMoney(returned, _currency);
  }
}
