import 'package:fundsy/features/security/domain/entities/access_log_entry.dart';
import 'package:fundsy/features/security/domain/entities/active_session.dart';

/// Account security, kept by the server. Every call needs a connection and
/// throws `ServiceUnavailableException` without one.
abstract interface class SecurityRepository {
  Future<bool> isTwoFactorEnabled();

  /// Two-factor authentication sends a verification code by email at each
  /// sign-in. Changing it needs the current password.
  Future<void> setTwoFactorEnabled(bool enabled, {required String currentPassword});

  Future<void> changePassword({required String currentPassword, required String newPassword});

  /// Newest first; [limit] null returns them all.
  Future<List<AccessLogEntry>> getAccessLogs({int? limit});

  /// This device's session first.
  Future<List<ActiveSession>> getActiveSessions();

  Future<void> logOutSession(String sessionId);
}
