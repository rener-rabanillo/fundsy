import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The session's tokens: a short-lived JWT access token and the opaque refresh
/// token that renews it (rotated on every refresh).
final class AuthTokens {
  const AuthTokens({required this.accessToken, required this.refreshToken});

  final String accessToken;
  final String refreshToken;

  factory AuthTokens.fromJson(Map<String, Object?> json) =>
      AuthTokens(accessToken: json['access_token'] as String, refreshToken: json['refresh_token'] as String);

  @override
  String toString() => 'AuthTokens(***)';
}

/// Where the session's tokens are kept. A device with a refresh token is
/// signed in.
abstract interface class TokenStore {
  Future<AuthTokens?> read();

  /// Saves a new session (and forgets that an earlier one expired).
  Future<void> write(AuthTokens tokens);

  /// Forgets the session: the user logged out.
  Future<void> clear();

  /// Forgets the session because the server refused it, and remembers that it
  /// expired: the user stays in the app with their local data until they log
  /// in again or log out.
  Future<void> expire();

  /// Whether the last session expired (see [expire]) instead of being ended.
  Future<bool> isExpired();
}

/// The tokens in the platform keystore (Android Keystore-backed), never in
/// SharedPreferences. Shared by the app and the background isolate, so a
/// refresh in one is seen by the other.
class SecureTokenStore implements TokenStore {
  const SecureTokenStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  static const String _accessKey = 'auth_access_token';
  static const String _refreshKey = 'auth_refresh_token';
  static const String _expiredKey = 'auth_session_expired';

  @override
  Future<AuthTokens?> read() async {
    final access = await _storage.read(key: _accessKey);
    final refresh = await _storage.read(key: _refreshKey);
    if (access == null || refresh == null) return null;
    return AuthTokens(accessToken: access, refreshToken: refresh);
  }

  @override
  Future<void> write(AuthTokens tokens) async {
    await _storage.write(key: _accessKey, value: tokens.accessToken);
    await _storage.write(key: _refreshKey, value: tokens.refreshToken);
    await _storage.delete(key: _expiredKey);
  }

  @override
  Future<void> clear() async {
    await _deleteTokens();
    await _storage.delete(key: _expiredKey);
  }

  @override
  Future<void> expire() async {
    await _deleteTokens();
    await _storage.write(key: _expiredKey, value: 'true');
  }

  @override
  Future<bool> isExpired() async => await _storage.read(key: _expiredKey) == 'true';

  Future<void> _deleteTokens() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
  }
}

/// Keeps the tokens in memory only (tests and tools).
class MemoryTokenStore implements TokenStore {
  MemoryTokenStore([this._tokens]);

  AuthTokens? _tokens;
  bool _expired = false;

  @override
  Future<AuthTokens?> read() async => _tokens;

  @override
  Future<void> write(AuthTokens tokens) async {
    _tokens = tokens;
    _expired = false;
  }

  @override
  Future<void> clear() async {
    _tokens = null;
    _expired = false;
  }

  @override
  Future<void> expire() async {
    _tokens = null;
    _expired = true;
  }

  @override
  Future<bool> isExpired() async => _expired;
}
