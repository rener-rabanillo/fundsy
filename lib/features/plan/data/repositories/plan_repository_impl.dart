import 'package:fundsy/core/database/db_codecs.dart';
import 'package:money2/money2.dart';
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
}
