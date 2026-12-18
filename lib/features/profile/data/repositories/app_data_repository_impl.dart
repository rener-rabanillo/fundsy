import 'package:fundsy/features/profile/data/datasources/app_data_local_datasource.dart';
import 'package:fundsy/features/profile/domain/repositories/app_data_repository.dart';

class AppDataRepositoryImpl implements AppDataRepository {
  const AppDataRepositoryImpl(this._localDatasource);

  final AppDataLocalDatasource _localDatasource;

  @override
  Future<void> eraseFinancialData() => _localDatasource.eraseFinancialData();
}
