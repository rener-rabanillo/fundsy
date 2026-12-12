import 'package:local_auth/local_auth.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/security/data/datasources/biometric_lock_local_datasource.dart';
import 'package:fundsy/features/security/domain/repositories/biometric_lock_repository.dart';

class BiometricLockRepositoryImpl implements BiometricLockRepository {
  const BiometricLockRepositoryImpl(this._local);

  final BiometricLockLocalDatasource _local;

  @override
  Future<bool> isEnabled() => _local.isEnabled();

  @override
  Future<void> setEnabled(bool value) => _local.setEnabled(value);

  @override
  Future<BiometricSupport> support() async {
    try {
      // The sensor first: a phone with no screen lock has no fingerprint
      // either, and should be told to set one up rather than "unsupported".
      if (!await _local.canCheckBiometrics()) return BiometricSupport.unsupported;
      return (await _local.enrolledBiometrics()).isEmpty ? BiometricSupport.notEnrolled : BiometricSupport.available;
    } catch (_) {
      return BiometricSupport.unsupported;
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    try {
      return await _local.authenticate(reason);
    } on LocalAuthException catch (error) {
      switch (error.code) {
        case LocalAuthExceptionCode.userCanceled ||
            LocalAuthExceptionCode.systemCanceled ||
            LocalAuthExceptionCode.timeout ||
            LocalAuthExceptionCode.authInProgress:
          return false;
        case LocalAuthExceptionCode.temporaryLockout || LocalAuthExceptionCode.biometricLockout:
          throw const RuleViolationException(
            'Too many attempts. Try again later.',
            code: AppErrorCode.biometricLockedOut,
          );
        case LocalAuthExceptionCode.noBiometricsEnrolled || LocalAuthExceptionCode.noCredentialsSet:
          throw const RuleViolationException(
            'Set up a fingerprint or face on this device first.',
            code: AppErrorCode.biometricNotEnrolled,
          );
        default:
          throw const RuleViolationException(
            "This device doesn't support biometrics.",
            code: AppErrorCode.biometricUnsupported,
          );
      }
    }
  }
}
