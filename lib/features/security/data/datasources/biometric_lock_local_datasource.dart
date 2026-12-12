import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The biometric lock setting (SharedPreferences, device-only) and the
/// device's biometric prompt (`local_auth`).
class BiometricLockLocalDatasource {
  BiometricLockLocalDatasource({SharedPreferencesAsync? preferences, LocalAuthentication? auth})
    : _preferences = preferences ?? SharedPreferencesAsync(),
      _auth = auth ?? LocalAuthentication();

  static const String _enabledKey = 'security_biometric_lock';

  final SharedPreferencesAsync _preferences;
  final LocalAuthentication _auth;

  Future<bool> isEnabled() async => await _preferences.getBool(_enabledKey) ?? false;

  Future<void> setEnabled(bool value) => _preferences.setBool(_enabledKey, value);

  /// True when the device has biometric hardware, enrolled or not.
  Future<bool> canCheckBiometrics() => _auth.canCheckBiometrics;

  Future<List<BiometricType>> enrolledBiometrics() => _auth.getAvailableBiometrics();

  /// The device's PIN, pattern or password is offered as a fallback, so a
  /// failed sensor or a lockout never locks the user out of the app.
  Future<bool> authenticate(String reason) =>
      _auth.authenticate(localizedReason: reason, persistAcrossBackgrounding: true);
}
