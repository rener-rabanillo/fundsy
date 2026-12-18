import 'package:fundsy/core/network/api_client.dart';
import 'package:fundsy/features/auth/data/models/auth_models.dart';

/// The server's `/auth` routes, plus `DELETE /user`. Throws `ApiException`.
class AuthRemoteDatasource {
  const AuthRemoteDatasource(this._client);

  final ApiClient _client;

  /// `POST /auth/register`: creates the unverified account and emails a
  /// `verify_email` code.
  Future<OtpDeliveryModel> register({required String name, required String email, required String password}) async =>
      OtpDeliveryModel.fromJson(
        await _client.post(
          '/auth/register',
          body: {'name': name, 'email': email, 'password': password},
          authenticated: false,
        ),
      );

  /// `POST /auth/login`.
  Future<LogInResponseModel> logIn({required String email, required String password}) async =>
      LogInResponseModel.fromJson(
        await _client.post('/auth/login', body: {'email': email, 'password': password}, authenticated: false),
      );

  /// `POST /auth/otp/request`: always answers the same, whether or not a
  /// code was sent.
  Future<OtpDeliveryModel> requestOtp({required String email, required String purpose}) async =>
      OtpDeliveryModel.fromJson(
        await _client.post(
          '/auth/otp/request',
          body: {'identifier': email, 'channel': 'email', 'purpose': purpose},
          authenticated: false,
        ),
      );

  /// `POST /auth/otp/verify` for `verify_email` (201) or
  /// `two_factor_authentication` (200); both answer `{ user, tokens }`.
  Future<SessionModel> verifyOtp({required String email, required String purpose, required String otp}) async =>
      SessionModel.fromJson(
        await _client.post(
          '/auth/otp/verify',
          body: {'identifier': email, 'purpose': purpose, 'otp': otp},
          authenticated: false,
        ),
      );

  /// `POST /auth/otp/verify` for `password_reset`: answers the single-use
  /// verification token that [resetPassword] needs (valid 10 minutes).
  Future<String> verifyPasswordResetOtp({required String email, required String otp}) async =>
      (await _client.post(
            '/auth/otp/verify',
            body: {'identifier': email, 'purpose': 'password_reset', 'otp': otp},
            authenticated: false,
          ))['verification_token']
          as String;

  /// `POST /auth/password/reset`: sets the new password and signs out every
  /// session. 422 `SAME_PASSWORD` leaves the token usable.
  Future<void> resetPassword({required String verificationToken, required String newPassword}) => _client.post(
    '/auth/password/reset',
    body: {'verification_token': verificationToken, 'new_password': newPassword},
    authenticated: false,
  );

  /// `POST /auth/logout`: deletes the session (idempotent).
  Future<void> logOut(String refreshToken) =>
      _client.post('/auth/logout', body: {'refresh_token': refreshToken}, authenticated: false);

  /// `GET /user`: the signed-in user's profile.
  Future<AuthUserModel> getUser() async =>
      AuthUserModel.fromJson((await _client.get('/user'))['user'] as Map<String, Object?>);

  /// `DELETE /user`: the account and all its synced data. A wrong password
  /// is 403 `INCORRECT_PASSWORD`.
  Future<void> deleteUser(String currentPassword) =>
      _client.delete('/user', body: {'current_password': currentPassword});
}
