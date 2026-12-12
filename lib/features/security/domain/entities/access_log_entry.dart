enum AccessAction { logIn, otpRequest, logOut, sync }

enum AccessStatus { success, failed }

/// One sign-in, verification code request, sign-out or sync, as recorded by
/// the server.
final class AccessLogEntry {
  const AccessLogEntry({
    required this.id,
    required this.occurredAt,
    required this.action,
    this.device,
    required this.status,
  });

  final String id;

  /// When it happened (UTC from the server; shown in local time).
  final DateTime occurredAt;
  final AccessAction action;

  /// The device as the server knows it (the app's `User-Agent`, e.g.
  /// `Fundsy/1.0.0 (Android)`); null when it didn't say.
  final String? device;
  final AccessStatus status;
}
