import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/security/data/datasources/security_remote_datasource.dart';
import 'package:fundsy/features/security/domain/entities/access_log_entry.dart';
import 'package:fundsy/features/security/domain/entities/active_session.dart';
import 'package:fundsy/features/security/domain/repositories/security_repository.dart';

/// Checks the connection before each call, so offline fails at once instead
/// of waiting on a request.
class SecurityRepositoryImpl implements SecurityRepository {
  const SecurityRepositoryImpl(this._remote, this._isOnline);

  final SecurityRemoteDatasource _remote;
  final Future<bool> Function() _isOnline;

  static const _offline = ServiceUnavailableException('You’re offline.', offline: true);

  Future<T> _online<T>(Future<T> Function() call) async {
    if (!await _isOnline()) throw _offline;
    return call();
  }

  @override
  Future<bool> isTwoFactorEnabled() => _online(_remote.isTwoFactorEnabled);

  @override
  Future<void> setTwoFactorEnabled(bool enabled, {required String currentPassword}) =>
      _online(() => _remote.setTwoFactorEnabled(enabled, currentPassword: currentPassword));

  @override
  Future<void> changePassword({required String currentPassword, required String newPassword}) =>
      _online(() => _remote.changePassword(currentPassword: currentPassword, newPassword: newPassword));

  @override
  Future<List<AccessLogEntry>> getAccessLogs({int? limit}) => _online(() => _remote.getAccessLogs(limit: limit));

  @override
  Future<List<ActiveSession>> getActiveSessions() => _online(_remote.getActiveSessions);

  @override
  Future<void> logOutSession(String sessionId) => _online(() => _remote.logOutSession(sessionId));
}
