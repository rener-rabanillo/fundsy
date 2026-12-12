import 'package:fundsy/features/auth/domain/repositories/auth_repository.dart';

class LogOut {
  const LogOut(this._repository);

  final AuthRepository _repository;

  Future<void> call() => _repository.logOut();
}
