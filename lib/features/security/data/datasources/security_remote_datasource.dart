import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/core/network/api_client.dart';
import 'package:fundsy/core/network/api_error_mapper.dart';
import 'package:fundsy/core/network/api_exception.dart';
import 'package:fundsy/features/security/domain/entities/access_log_entry.dart';
import 'package:fundsy/features/security/domain/entities/active_session.dart';

/// The server's account-security API.
abstract interface class SecurityRemoteDatasource {
  Future<bool> isTwoFactorEnabled();

  Future<void> setTwoFactorEnabled(bool enabled, {required String currentPassword});

  Future<void> changePassword({required String currentPassword, required String newPassword});

  Future<List<AccessLogEntry>> getAccessLogs({int? limit});

  Future<List<ActiveSession>> getActiveSessions();

  Future<void> logOutSession(String sessionId);
}

/// For tests and builds without a server: every call fails with
/// [ServiceUnavailableException].
class UnconfiguredSecurityRemoteDatasource implements SecurityRemoteDatasource {
  const UnconfiguredSecurityRemoteDatasource();

  static const _unavailable = ServiceUnavailableException('The Fundsy server isn’t available.');

  @override
  Future<bool> isTwoFactorEnabled() async => throw _unavailable;

  @override
  Future<void> setTwoFactorEnabled(bool enabled, {required String currentPassword}) async => throw _unavailable;

  @override
  Future<void> changePassword({required String currentPassword, required String newPassword}) async =>
      throw _unavailable;

  @override
  Future<List<AccessLogEntry>> getAccessLogs({int? limit}) async => throw _unavailable;

  @override
  Future<List<ActiveSession>> getActiveSessions() async => throw _unavailable;

  @override
  Future<void> logOutSession(String sessionId) async => throw _unavailable;
}

/// The server's `/user` security routes. Throws `AppException`s (mapped from
/// the server's codes).
class ApiSecurityRemoteDatasource implements SecurityRemoteDatasource {
  const ApiSecurityRemoteDatasource(this._client);

  final ApiClient _client;

  Future<Map<String, Object?>> _call(Future<Map<String, Object?>> Function() request) async {
    try {
      return await request();
    } on ApiException catch (error) {
      throw ApiErrorMapper.toAppException(error);
    }
  }

  /// `GET /user` → `user.two_factor_enabled`.
  @override
  Future<bool> isTwoFactorEnabled() async {
    final data = await _call(() => _client.get('/user'));
    return (data['user'] as Map<String, Object?>)['two_factor_enabled'] == true;
  }

  /// `PATCH /user/two-factor` `{ enabled, current_password }`.
  @override
  Future<void> setTwoFactorEnabled(bool enabled, {required String currentPassword}) =>
      _call(() => _client.patch('/user/two-factor', body: {'enabled': enabled, 'current_password': currentPassword}));

  /// `PATCH /user/password`; the server signs out every other session.
  @override
  Future<void> changePassword({required String currentPassword, required String newPassword}) => _call(
    () => _client.patch('/user/password', body: {'current_password': currentPassword, 'new_password': newPassword}),
  );

  /// The server's page size limit for access logs.
  static const int maxPage = 200;

  /// `GET /user/access-logs`, newest first. A null [limit] follows `has_more`
  /// page by page (the server keeps 90 days).
  @override
  Future<List<AccessLogEntry>> getAccessLogs({int? limit}) async {
    final entries = <AccessLogEntry>[];
    String? before;
    while (true) {
      final pageSize = limit == null ? maxPage : (limit - entries.length).clamp(1, maxPage);
      final data = await _call(
        () => _client.get('/user/access-logs', query: {'limit': pageSize, 'before': ?before}),
      );
      final page = [for (final json in data['access_logs'] as List) _accessLog(json as Map<String, Object?>)];
      entries.addAll(page);
      final done = data['has_more'] != true || page.isEmpty || (limit != null && entries.length >= limit);
      if (done) return entries;
      before = page.last.id;
    }
  }

  /// `GET /user/sessions`.
  @override
  Future<List<ActiveSession>> getActiveSessions() async {
    final data = await _call(() => _client.get('/user/sessions'));
    return [
      for (final json in (data['sessions'] as List).cast<Map<String, Object?>>())
        ActiveSession(
          id: json['id'] as String,
          device: json['device'] as String?,
          lastActiveAt: DateTime.parse(json['last_used_at'] as String),
          isCurrent: json['is_current'] == true,
        ),
    ];
  }

  /// `DELETE /user/sessions/:id`: signs that device out.
  @override
  Future<void> logOutSession(String sessionId) => _call(() => _client.delete('/user/sessions/$sessionId'));

  static AccessLogEntry _accessLog(Map<String, Object?> json) => AccessLogEntry(
    id: json['id'] as String,
    occurredAt: DateTime.parse(json['occurred_at'] as String),
    action: switch (json['action']) {
      'log_in' => AccessAction.logIn,
      'otp_request' => AccessAction.otpRequest,
      'log_out' => AccessAction.logOut,
      _ => AccessAction.sync,
    },
    device: json['device'] as String?,
    status: json['status'] == 'success' ? AccessStatus.success : AccessStatus.failed,
  );
}
