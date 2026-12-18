import 'package:shared_preferences/shared_preferences.dart';
import 'package:fundsy/core/database/app_database.dart';
import 'package:fundsy/core/network/api_error_mapper.dart';
import 'package:fundsy/core/network/api_exception.dart';
import 'package:fundsy/core/network/token_store.dart';
import 'package:fundsy/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:fundsy/features/auth/data/models/auth_models.dart';
import 'package:fundsy/features/auth/domain/entities/auth_entities.dart';
import 'package:fundsy/features/auth/domain/repositories/auth_repository.dart';

/// Authenticates against the Fundsy server. The session's tokens live in the
/// [TokenStore] (the platform keystore); the device is signed in while it
/// holds a refresh token. Passwords are never stored.
class RemoteAuthRepository implements AuthRepository {
  /// [clearSettings] erases the app's settings (SharedPreferences by default).
  RemoteAuthRepository(this._remote, this._tokens, {AppDatabase? database, Future<void> Function()? clearSettings})
    : _database = database ?? AppDatabase.instance,
      _clearSettings = clearSettings ?? SharedPreferencesAsync().clear;

  final AuthRemoteDatasource _remote;
  final TokenStore _tokens;
  final AppDatabase _database;
  final Future<void> Function() _clearSettings;

  Future<T> _call<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on ApiException catch (error) {
      throw ApiErrorMapper.toAppException(error);
    }
  }

  @override
  Future<bool> isSignedIn() async => await _tokens.read() != null;

  @override
  Future<bool> isSessionExpired() async => await _tokens.read() == null && await _tokens.isExpired();

  @override
  Future<VerificationChallenge> signUp({
    required String preferredName,
    required String email,
    required String password,
  }) => _call(() async {
    final delivery = await _remote.register(name: preferredName, email: email, password: password);
    return delivery.toChallenge(email, VerificationPurpose.verifyEmail);
  });

  @override
  Future<SignInResult> logIn({required String email, required String password}) async {
    try {
      return switch (await _remote.logIn(email: email, password: password)) {
        SessionResponseModel(:final session) => SignedIn(await _start(session)),
        TwoFactorRequiredModel(:final delivery) => VerificationRequired(
          delivery.toChallenge(email, VerificationPurpose.twoFactor),
        ),
      };
    } on ApiException catch (error) {
      if (error.code != 'EMAIL_NOT_VERIFIED') throw ApiErrorMapper.toAppException(error);
      // The password was right but the sign-up was never finished: send a
      // verification code and finish it now.
      return VerificationRequired(await _requestVerifyEmail(email));
    }
  }

  Future<VerificationChallenge> _requestVerifyEmail(String email) async {
    const purpose = VerificationPurpose.verifyEmail;
    try {
      final delivery = await _remote.requestOtp(email: email, purpose: purpose.wireValue);
      return delivery.toChallenge(email, purpose);
    } on ApiException catch (error) {
      // A code sent less than a minute ago still works.
      if (error.code != 'TOO_MANY_REQUESTS') throw ApiErrorMapper.toAppException(error);
      return VerificationChallenge(
        email: email,
        purpose: purpose,
        resendAfter: Duration(seconds: error.retryAfterSeconds ?? 60),
      );
    }
  }

  @override
  Future<AuthenticatedUser> verifyCode(VerificationChallenge challenge, String code) => _call(() async {
    final session = await _remote.verifyOtp(email: challenge.email, purpose: challenge.purpose.wireValue, otp: code);
    return _start(session);
  });

  @override
  Future<VerificationChallenge> resendCode(VerificationChallenge challenge) => _call(() async {
    final delivery = await _remote.requestOtp(email: challenge.email, purpose: challenge.purpose.wireValue);
    return delivery.toChallenge(challenge.email, challenge.purpose);
  });

  @override
  Future<Duration> requestPasswordReset(String email) async {
    try {
      final delivery = await _remote.requestOtp(email: email, purpose: 'password_reset');
      return Duration(seconds: delivery.resendAfterSeconds);
    } on ApiException catch (error) {
      // A code sent less than a minute ago still works.
      if (error.code != 'TOO_MANY_REQUESTS') throw ApiErrorMapper.toAppException(error);
      return Duration(seconds: error.retryAfterSeconds ?? 60);
    }
  }

  @override
  Future<String> verifyPasswordResetCode(String email, String code) =>
      _call(() => _remote.verifyPasswordResetOtp(email: email, otp: code));

  @override
  Future<void> resetPassword(String verificationToken, String newPassword) =>
      _call(() => _remote.resetPassword(verificationToken: verificationToken, newPassword: newPassword));

  Future<AuthenticatedUser> _start(SessionModel session) async {
    await _tokens.write(session.tokens);
    try {
      // The sign-in answer has no profile version; the profile does.
      return (await _remote.getUser()).toEntity();
    } on ApiException {
      return session.user.toEntity();
    }
  }

  @override
  Future<void> logOut() async {
    final tokens = await _tokens.read();
    await _tokens.clear();
    if (tokens == null) return;
    try {
      await _remote.logOut(tokens.refreshToken);
    } on ApiException {
      // Offline or already gone: the session expires on its own, and this
      // device no longer holds its token.
    }
  }

  @override
  Future<void> deleteAccount({required String password}) async {
    // The server first: erasing the device while the account survives on the
    // server would look like a deletion that never happened.
    await _call(() => _remote.deleteUser(password));
    await _tokens.clear();
    await eraseLocalData();
  }

  @override
  Future<void> eraseLocalData() async {
    await _database.deleteAll();
    await _clearSettings();
  }
}
