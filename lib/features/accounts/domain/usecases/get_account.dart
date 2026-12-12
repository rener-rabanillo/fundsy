import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/accounts/domain/repositories/account_repository.dart';

class GetAccount {
  const GetAccount(this._repository);

  final AccountRepository _repository;

  Future<Account?> call(String id) {
    if (id.trim().isEmpty) {
      throw ArgumentError('Account ID is required.', 'id');
    }
    return _repository.getById(id);
  }
}
