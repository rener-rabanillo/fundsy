import 'package:fundsy/features/auth/domain/repositories/auth_repository.dart';

class DeleteAccount {
  const DeleteAccount(this._repository);

  final AuthRepository _repository;

  /// Throws [ArgumentError] when [password] is empty.
  Future<void> call({required String password}) {
    if (password.isEmpty) throw ArgumentError.value(password, 'password', 'The current password is required.');
    return _repository.deleteAccount(password: password);
  }
}
