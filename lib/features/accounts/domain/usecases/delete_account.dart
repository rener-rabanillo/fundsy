import 'package:fundsy/features/accounts/domain/repositories/account_repository.dart';

class DeleteAccount {
  const DeleteAccount(this._repository);

  final AccountRepository _repository;

  Future<void> call(String id) async {
    if (id.trim().isEmpty) {
      throw ArgumentError('Account ID is required.', 'id');
    }

    await _repository.delete(id);
  }
}
