import 'package:fundsy/core/network/token_store.dart';
import 'package:fundsy/features/auth/domain/entities/auth_entities.dart';

/// The server's `purpose` value for each verification purpose.
extension VerificationPurposeWire on VerificationPurpose {
  String get wireValue => switch (this) {
    VerificationPurpose.verifyEmail => 'verify_email',
    VerificationPurpose.twoFactor => 'two_factor_authentication',
  };
}

/// `user` in a sign-in answer (`{ id, name, email, created_at }`) or from
/// `GET /user` (plus `version`, `two_factor_enabled`, `updated_at`).
class AuthUserModel {
  const AuthUserModel({required this.id, required this.name, required this.email, this.version = 0});

  final String id;
  final String name;
  final String email;

  /// Only `GET /user` sends it.
  final int version;

  factory AuthUserModel.fromJson(Map<String, Object?> json) => AuthUserModel(
    id: json['id'] as String,
    name: json['name'] as String,
    email: json['email'] as String,
    version: json['version'] as int? ?? 0,
  );

  AuthenticatedUser toEntity() => AuthenticatedUser(id: id, name: name, email: email, profileVersion: version);
}

/// `data: { user, tokens }`, answered by a sign-in or a verified code.
class SessionModel {
  const SessionModel({required this.user, required this.tokens});

  final AuthUserModel user;
  final AuthTokens tokens;

  factory SessionModel.fromJson(Map<String, Object?> json) => SessionModel(
    user: AuthUserModel.fromJson(json['user'] as Map<String, Object?>),
    tokens: AuthTokens.fromJson(json['tokens'] as Map<String, Object?>),
  );
}

/// `data: { expires_in_seconds, resend_after_seconds }`, answered when a code
/// is (or would be) emailed.
class OtpDeliveryModel {
  const OtpDeliveryModel({required this.expiresInSeconds, required this.resendAfterSeconds});

  final int expiresInSeconds;
  final int resendAfterSeconds;

  factory OtpDeliveryModel.fromJson(Map<String, Object?> json) => OtpDeliveryModel(
    expiresInSeconds: json['expires_in_seconds'] as int? ?? 300,
    resendAfterSeconds: json['resend_after_seconds'] as int? ?? 60,
  );

  VerificationChallenge toChallenge(String email, VerificationPurpose purpose) => VerificationChallenge(
    email: email,
    purpose: purpose,
    codeLifetime: Duration(seconds: expiresInSeconds),
    resendAfter: Duration(seconds: resendAfterSeconds),
  );
}

/// A log in's answer: a session, or (two-factor on) a code was emailed.
sealed class LogInResponseModel {
  const LogInResponseModel();

  factory LogInResponseModel.fromJson(Map<String, Object?> json) => json['two_factor_required'] == true
      ? TwoFactorRequiredModel(OtpDeliveryModel.fromJson(json))
      : SessionResponseModel(SessionModel.fromJson(json));
}

final class SessionResponseModel extends LogInResponseModel {
  const SessionResponseModel(this.session);

  final SessionModel session;
}

final class TwoFactorRequiredModel extends LogInResponseModel {
  const TwoFactorRequiredModel(this.delivery);

  final OtpDeliveryModel delivery;
}
