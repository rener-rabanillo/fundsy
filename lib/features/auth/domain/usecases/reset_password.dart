import 'package:fundsy/features/auth/domain/repositories/auth_repository.dart';

/// Forgot password, step 1: emails a reset code. Returns how long to wait
/// before asking for another one.
class RequestPasswordReset {
  const RequestPasswordReset(this._repository);

  final AuthRepository _repository;

  Future<Duration> call(String email) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty) throw ArgumentError.value(email, 'email', 'Must not be empty.');
    return _repository.requestPasswordReset(trimmed);
  }
}

/// Forgot password, step 2: checks the emailed code and returns the token
/// for [ResetPassword].
class VerifyPasswordResetCode {
  const VerifyPasswordResetCode(this._repository);

  final AuthRepository _repository;

  static final RegExp _sixDigits = RegExp(r'^\d{6}$');

  Future<String> call(String email, String code) async {
    final trimmed = code.trim();
    if (!_sixDigits.hasMatch(trimmed)) throw ArgumentError.value(code, 'code', 'Must be 6 digits.');
    return _repository.verifyPasswordResetCode(email.trim(), trimmed);
  }
}

/// Forgot password, step 3: sets the new password. The server refuses the
/// current one (`AppErrorCode.samePassword`) and weak ones.
class ResetPassword {
  const ResetPassword(this._repository);

  final AuthRepository _repository;

  Future<void> call(String verificationToken, String newPassword) async {
    if (verificationToken.isEmpty) {
      throw ArgumentError.value(verificationToken, 'verificationToken', 'Must not be empty.');
    }
    if (newPassword.isEmpty) throw ArgumentError.value(newPassword, 'newPassword', 'Must not be empty.');
    return _repository.resetPassword(verificationToken, newPassword);
  }
}
