/// Whether this device can lock the app with biometrics.
enum BiometricSupport {
  /// Biometrics are set up.
  available,

  /// The device has a sensor, but no fingerprint or face is enrolled.
  notEnrolled,

  /// No biometric hardware, or the platform isn't supported.
  unsupported,
}

/// The biometric app lock: a device-only setting (never synced) plus the
/// device's biometric prompt.
abstract interface class BiometricLockRepository {
  Future<bool> isEnabled();

  Future<void> setEnabled(bool value);

  Future<BiometricSupport> support();

  /// Shows the device prompt with [reason]. True when the user passed it,
  /// false when they cancelled or failed. Throws `RuleViolationException`
  /// when biometrics are locked out or unavailable.
  Future<bool> authenticate(String reason);
}
