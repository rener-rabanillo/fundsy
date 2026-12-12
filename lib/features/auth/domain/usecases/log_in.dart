import 'package:fundsy/features/auth/domain/entities/auth_entities.dart';
import 'package:fundsy/features/auth/domain/repositories/auth_repository.dart';

class LogIn {
  const LogIn(this._repository);

  final AuthRepository _repository;

  Future<SignInResult> call({required String email, required String password}) async {
    if (email.trim().isEmpty) throw ArgumentError('Email address is required.', 'email');
    if (password.isEmpty) throw ArgumentError('Password is required.', 'password');
    return _repository.logIn(email: email.trim(), password: password);
  }
}
