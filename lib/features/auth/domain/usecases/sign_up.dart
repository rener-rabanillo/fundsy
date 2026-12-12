import 'package:fundsy/features/auth/domain/entities/auth_entities.dart';
import 'package:fundsy/features/auth/domain/repositories/auth_repository.dart';

class SignUp {
  const SignUp(this._repository);

  final AuthRepository _repository;

  /// Returns the emailed code's challenge; the account is usable once
  /// [VerifyCode] succeeds.
  Future<VerificationChallenge> call({
    required String preferredName,
    required String email,
    required String password,
  }) async {
    if (preferredName.trim().isEmpty) throw ArgumentError('Preferred name is required.', 'preferredName');
    if (email.trim().isEmpty) throw ArgumentError('Email address is required.', 'email');
    if (password.isEmpty) throw ArgumentError('Password is required.', 'password');
    return _repository.signUp(preferredName: preferredName.trim(), email: email.trim(), password: password);
  }
}
