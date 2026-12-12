import 'package:money2/money2.dart';
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/features/budgets/data/datasources/budget_local_datasource.dart';
import 'package:fundsy/features/budgets/domain/entities/budget.dart';
import 'package:fundsy/features/budgets/domain/repositories/budget_repository.dart';

class BudgetRepositoryImpl implements BudgetRepository {
  /// [_currency] is the app-wide currency setting; stored minor units are
  /// read as Money in this currency.
  const BudgetRepositoryImpl(this._localDataSource, this._currency);

  final BudgetLocalDatasource _localDataSource;
  final Currency _currency;

  @override
  Future<List<Budget>> getForMonth(YearMonth month) async {
    final models = await _localDataSource.getForMonth(DbCodecs.encodeMonth(month));
    return models.map((model) => model.toEntity(_currency)).toList(growable: false);
  }

  @override
  Future<Budget?> getOne(String categoryId, YearMonth month) async {
    final model = await _localDataSource.getOne(DbCodecs.encodeId(categoryId), DbCodecs.encodeMonth(month));
    return model?.toEntity(_currency);
  }
}
