import 'package:fundsy/features/auth/domain/entities/auth_entities.dart';
import 'package:fundsy/features/auth/domain/repositories/auth_repository.dart';

class VerifyCode {
  const VerifyCode(this._repository);

  final AuthRepository _repository;

  static final RegExp _sixDigits = RegExp(r'^\d{6}$');

  Future<AuthenticatedUser> call(VerificationChallenge challenge, String code) async {
    final trimmed = code.trim();
    if (!_sixDigits.hasMatch(trimmed)) throw ArgumentError.value(code, 'code', 'Must be 6 digits.');
    return _repository.verifyCode(challenge, trimmed);
  }
}

class ResendCode {
  const ResendCode(this._repository);

  final AuthRepository _repository;

  Future<VerificationChallenge> call(VerificationChallenge challenge) => _repository.resendCode(challenge);
}
