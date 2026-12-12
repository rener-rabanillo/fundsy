import 'package:fundsy/features/accounts/domain/repositories/account_repository.dart';

class CloseAccount {
  const CloseAccount(this._repository);

  final AccountRepository _repository;

  Future<void> call(String id, bool value) async {
    if (id.trim().isEmpty) {
      throw ArgumentError('Account ID is required.', 'id');
    }

    await _repository.close(id, value);
  }
}
