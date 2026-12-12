import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/security/domain/repositories/biometric_lock_repository.dart';

/// Turns the biometric app lock on or off. Either way the user proves who
/// they are first, so someone holding an unlocked phone can't switch it off.
class SetBiometricLock {
  const SetBiometricLock(this._repository);

  final BiometricLockRepository _repository;

  /// Returns the setting afterwards (unchanged when the prompt was
  /// cancelled). Throws [RuleViolationException] when turning it on on a
  /// device without enrolled biometrics.
  Future<bool> call(bool enable, {required String reason}) async {
    final current = await _repository.isEnabled();
    if (enable == current) return current;
    final support = await _repository.support();
    if (enable) {
      switch (support) {
        case BiometricSupport.available:
          break;
        case BiometricSupport.notEnrolled:
          throw const RuleViolationException(
            'Set up a fingerprint or face on this device first.',
            code: AppErrorCode.biometricNotEnrolled,
          );
        case BiometricSupport.unsupported:
          throw const RuleViolationException(
            "This device doesn't support biometrics.",
            code: AppErrorCode.biometricUnsupported,
          );
      }
    }
    // A device whose biometrics were removed can still turn the lock off.
    if (support == BiometricSupport.available && !await _repository.authenticate(reason)) return current;
    await _repository.setEnabled(enable);
    return enable;
  }
}

/// Unlocks the app. True when the user passed the prompt; also true when the
/// device can no longer check biometrics, so the user is never locked out.
class UnlockApp {
  const UnlockApp(this._repository);

  final BiometricLockRepository _repository;

  Future<bool> call({required String reason}) async {
    if (await _repository.support() != BiometricSupport.available) return true;
    return _repository.authenticate(reason);
  }
}
