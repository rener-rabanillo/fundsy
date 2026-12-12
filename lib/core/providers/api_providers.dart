import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fundsy/core/network/api_client.dart';
import 'package:fundsy/core/network/token_store.dart';
import 'package:fundsy/core/sync/sync_remote_datasource.dart';

/// Where the session's tokens are kept (the platform keystore).
final tokenStoreProvider = Provider<TokenStore>((ref) => const SecureTokenStore());

/// The app's one HTTP client for the Fundsy server. `main` overrides it with
/// the instance it built before `runApp`.
final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient(ref.watch(tokenStoreProvider));
  ref.onDispose(client.close);
  return client;
});

/// Pushes the sync outbox to the server (and pulls changes).
final syncRemoteDatasourceProvider = Provider<ApiSyncRemoteDatasource>(
  (ref) => ApiSyncRemoteDatasource(ref.watch(apiClientProvider)),
);
