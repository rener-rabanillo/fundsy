import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fundsy/features/auth/presentation/providers/auth_providers.dart';
import 'package:fundsy/features/security/data/datasources/biometric_lock_local_datasource.dart';
import 'package:fundsy/features/security/data/repositories/biometric_lock_repository_impl.dart';
import 'package:fundsy/features/security/domain/repositories/biometric_lock_repository.dart';
import 'package:fundsy/features/security/domain/usecases/biometric_lock_usecases.dart';

final biometricLockRepositoryProvider = Provider<BiometricLockRepository>(
  (ref) => BiometricLockRepositoryImpl(BiometricLockLocalDatasource()),
);

/// The biometric lock setting read before the first frame (`main` overrides
/// it), so a locked app never shows its data.
final initialBiometricLockProvider = Provider<bool>((ref) => false);

/// Whether the biometric app lock is on (the Security screen's switch).
final biometricLockProvider = NotifierProvider<BiometricLockController, bool>(BiometricLockController.new);

class BiometricLockController extends Notifier<bool> {
  bool _busy = false;

  @override
  bool build() => ref.read(initialBiometricLockProvider);

  /// Asks for biometrics, then turns the lock on or off. Throws the
  /// `RuleViolationException` of [SetBiometricLock].
  Future<void> set(bool enable, {required String reason}) async {
    if (_busy) return;
    _busy = true;
    try {
      state = await SetBiometricLock(ref.read(biometricLockRepositoryProvider))(enable, reason: reason);
    } finally {
      _busy = false;
    }
  }

  /// After the device's data is erased (Delete account), the lock is off.
  void forget() => state = false;
}

/// True while the app is locked: at launch when the lock is on, and after
/// [AppLockController.relockAfter] in the background. Never while signed out.
final appLockProvider = NotifierProvider<AppLockController, bool>(AppLockController.new);

class AppLockController extends Notifier<bool> {
  /// How long the app may stay in the background before it locks again, so
  /// a quick trip to the file picker or camera doesn't ask again.
  static const Duration relockAfter = Duration(minutes: 1);

  DateTime? _hiddenAt;
  bool _unlocking = false;

  @override
  bool build() {
    final signedIn = ref.watch(authControllerProvider);
    // Turning the lock on from the Security screen doesn't lock the open app.
    return signedIn && ref.read(initialBiometricLockProvider);
  }

  void onHidden() => _hiddenAt ??= DateTime.now();

  void onShown() {
    final hiddenAt = _hiddenAt;
    _hiddenAt = null;
    if (hiddenAt == null || state || _unlocking) return;
    if (ref.read(authControllerProvider) &&
        ref.read(biometricLockProvider) &&
        DateTime.now().difference(hiddenAt) >= relockAfter) {
      state = true;
    }
  }

  /// Shows the device prompt; unlocks when the user passes it.
  Future<void> unlock({required String reason}) async {
    if (_unlocking || !state) return;
    _unlocking = true;
    try {
      if (await UnlockApp(ref.read(biometricLockRepositoryProvider))(reason: reason)) state = false;
    } finally {
      _unlocking = false;
    }
  }
}
