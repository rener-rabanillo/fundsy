import 'package:fundsy/features/security/domain/entities/access_log_entry.dart';
import 'package:fundsy/features/security/domain/entities/active_session.dart';
import 'package:fundsy/features/security/domain/repositories/security_repository.dart';

class GetAccessLogs {
  const GetAccessLogs(this._repository);

  final SecurityRepository _repository;

  Future<List<AccessLogEntry>> call({int? limit}) {
    if (limit != null && limit <= 0) throw ArgumentError.value(limit, 'limit', 'Must be positive.');
    return _repository.getAccessLogs(limit: limit);
  }
}

class GetActiveSessions {
  const GetActiveSessions(this._repository);

  final SecurityRepository _repository;

  Future<List<ActiveSession>> call() async {
    final sessions = await _repository.getActiveSessions();
    return [...sessions.where((session) => session.isCurrent), ...sessions.where((session) => !session.isCurrent)];
  }
}

class LogOutSession {
  const LogOutSession(this._repository);

  final SecurityRepository _repository;

  /// This device's own session is logged out with Log out instead.
  Future<void> call(ActiveSession session) {
    if (session.isCurrent) throw ArgumentError.value(session.id, 'session', 'Use Log out for this device.');
    return _repository.logOutSession(session.id);
  }
}

class SetTwoFactorEnabled {
  const SetTwoFactorEnabled(this._repository);

  final SecurityRepository _repository;

  Future<void> call(bool enabled, {required String currentPassword}) {
    if (currentPassword.isEmpty) throw ArgumentError('Current password is required.', 'currentPassword');
    return _repository.setTwoFactorEnabled(enabled, currentPassword: currentPassword);
  }
}

class ChangePassword {
  const ChangePassword(this._repository);

  final SecurityRepository _repository;

  Future<void> call({required String currentPassword, required String newPassword}) {
    if (currentPassword.isEmpty) throw ArgumentError('Current password is required.', 'currentPassword');
    if (newPassword.isEmpty) throw ArgumentError('New password is required.', 'newPassword');
    if (newPassword == currentPassword) {
      throw ArgumentError('The new password must be different.', 'newPassword');
    }
    return _repository.changePassword(currentPassword: currentPassword, newPassword: newPassword);
  }
}
