import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fundsy/core/network/connection_monitor.dart';
import 'package:fundsy/core/providers/api_providers.dart';
import 'package:fundsy/features/security/data/datasources/security_remote_datasource.dart';
import 'package:fundsy/features/security/data/repositories/security_repository_impl.dart';
import 'package:fundsy/features/security/domain/entities/access_log_entry.dart';
import 'package:fundsy/features/security/domain/entities/active_session.dart';
import 'package:fundsy/features/security/domain/repositories/security_repository.dart';
import 'package:fundsy/features/security/domain/usecases/security_usecases.dart';

final securityRepositoryProvider = Provider<SecurityRepository>(
  (ref) => SecurityRepositoryImpl(
    ApiSecurityRemoteDatasource(ref.watch(apiClientProvider)),
    ref.read(connectionMonitorProvider.notifier).isOnline,
  ),
);

// Each one reloads when the connection changes, so coming back online fills
// the screen in.

final twoFactorEnabledProvider = FutureProvider.autoDispose<bool>((ref) {
  ref.watch(connectionMonitorProvider);
  return ref.watch(securityRepositoryProvider).isTwoFactorEnabled();
});

/// The latest access log entries; a null limit loads them all.
final accessLogsProvider = FutureProvider.autoDispose.family<List<AccessLogEntry>, int?>((ref, limit) {
  ref.watch(connectionMonitorProvider);
  return GetAccessLogs(ref.watch(securityRepositoryProvider))(limit: limit);
});

final activeSessionsProvider = FutureProvider.autoDispose<List<ActiveSession>>((ref) {
  ref.watch(connectionMonitorProvider);
  return GetActiveSessions(ref.watch(securityRepositoryProvider))();
});
