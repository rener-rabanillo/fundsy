import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/security/domain/repositories/biometric_lock_repository.dart';
import 'package:fundsy/features/security/domain/usecases/biometric_lock_usecases.dart';

class _FakeBiometrics implements BiometricLockRepository {
  bool enabled = false;
  BiometricSupport supportValue = BiometricSupport.available;
  bool passes = true;
  int prompts = 0;

  @override
  Future<bool> isEnabled() async => enabled;

  @override
  Future<void> setEnabled(bool value) async => enabled = value;

  @override
  Future<BiometricSupport> support() async => supportValue;

  @override
  Future<bool> authenticate(String reason) async {
    prompts++;
    return passes;
  }
}

void main() {
  late _FakeBiometrics biometrics;

  setUp(() => biometrics = _FakeBiometrics());

  group('SetBiometricLock', () {
    test('turns the lock on after the user passes the prompt', () async {
      expect(await SetBiometricLock(biometrics)(true, reason: 'r'), isTrue);
      expect(biometrics.enabled, isTrue);
      expect(biometrics.prompts, 1);
    });

    test('keeps the setting when the prompt is cancelled', () async {
      biometrics.passes = false;

      expect(await SetBiometricLock(biometrics)(true, reason: 'r'), isFalse);
      expect(biometrics.enabled, isFalse);
    });

    test('needs enrolled biometrics to turn on', () async {
      biometrics.supportValue = BiometricSupport.notEnrolled;

      await expectLater(
        SetBiometricLock(biometrics)(true, reason: 'r'),
        throwsA(isA<RuleViolationException>().having((e) => e.code, 'code', AppErrorCode.biometricNotEnrolled)),
      );
      biometrics.supportValue = BiometricSupport.unsupported;
      await expectLater(
        SetBiometricLock(biometrics)(true, reason: 'r'),
        throwsA(isA<RuleViolationException>().having((e) => e.code, 'code', AppErrorCode.biometricUnsupported)),
      );
      expect(biometrics.prompts, 0);
    });

    test('asks again before turning it off', () async {
      biometrics.enabled = true;
      biometrics.passes = false;

      expect(await SetBiometricLock(biometrics)(false, reason: 'r'), isTrue);
      biometrics.passes = true;
      expect(await SetBiometricLock(biometrics)(false, reason: 'r'), isFalse);
      expect(biometrics.prompts, 2);
    });

    test('turns off without a prompt once the device lost its biometrics', () async {
      biometrics.enabled = true;
      biometrics.supportValue = BiometricSupport.notEnrolled;

      expect(await SetBiometricLock(biometrics)(false, reason: 'r'), isFalse);
      expect(biometrics.prompts, 0);
    });
  });

  group('UnlockApp', () {
    test('unlocks when the user passes the prompt', () async {
      expect(await UnlockApp(biometrics)(reason: 'r'), isTrue);
      biometrics.passes = false;
      expect(await UnlockApp(biometrics)(reason: 'r'), isFalse);
    });

    test('never locks the user out of a device without biometrics', () async {
      biometrics.supportValue = BiometricSupport.unsupported;

      expect(await UnlockApp(biometrics)(reason: 'r'), isTrue);
      expect(biometrics.prompts, 0);
    });
  });
}
