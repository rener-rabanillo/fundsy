import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/core/network/api_exception.dart';

/// Turns server failures into the `AppException`s the presentation layer
/// knows how to word. Used by remote repositories and datasources.
abstract final class ApiErrorMapper {
  static AppException toAppException(ApiException error) => switch (error.code) {
    ApiException.networkError ||
    ApiException.badResponse => const ServiceUnavailableException('The Fundsy server can’t be reached.'),
    ApiException.notSignedIn ||
    'INVALID_REFRESH_TOKEN' ||
    'TOKEN_EXPIRED' ||
    'INVALID_TOKEN' ||
    'USER_NOT_FOUND' => const AuthException('The session has ended.', code: AppErrorCode.sessionExpired),
    'INVALID_CREDENTIALS' => const AuthException('Wrong email or password.', code: AppErrorCode.invalidCredentials),
    'EMAIL_NOT_VERIFIED' => const AuthException('The email isn’t verified.', code: AppErrorCode.emailNotVerified),
    'EMAIL_TAKEN' => const AuthException('The email is taken.', code: AppErrorCode.emailTaken),
    'INVALID_EMAIL' || 'INVALID_IDENTIFIER' => const AuthException('Invalid email.', code: AppErrorCode.invalidEmail),
    'INVALID_NAME' => const AuthException('Invalid name.', code: AppErrorCode.invalidName),
    'WEAK_PASSWORD' => const AuthException('Weak password.', code: AppErrorCode.weakPassword),
    'INCORRECT_PASSWORD' => const AuthException('Wrong current password.', code: AppErrorCode.incorrectPassword),
    'SAME_PASSWORD' => const AuthException('The new password is the current one.', code: AppErrorCode.samePassword),
    'INVALID_VERIFICATION_TOKEN' => const AuthException('The password reset expired.', code: AppErrorCode.resetExpired),
    'INVALID_OTP' => const AuthException('Wrong or expired code.', code: AppErrorCode.invalidCode),
    'AI_QUOTA_EXCEEDED' => QuotaExceededException('The daily chat allowance is used up.', resetsAt: _resetsAt(error)),
    'TOO_MANY_REQUESTS' => AuthException(
      'Rate limited.',
      code: AppErrorCode.tooManyRequests,
      args: {'seconds': ?error.retryAfterSeconds},
    ),
    _ when error.isServerUnavailable => const ServiceUnavailableException('The Fundsy server isn’t available.'),
    _ => RuleViolationException('The server refused the request (${error.code}).', code: AppErrorCode.requestRefused),
  };

  /// `details.resets_at` (UTC) in local time; without it, `retry_after_seconds`
  /// from now, or a day from now.
  static DateTime _resetsAt(ApiException error) {
    final resetsAt = DateTime.tryParse(error.details['resets_at'] as String? ?? '');
    if (resetsAt != null) return resetsAt.toLocal();
    return DateTime.now().add(Duration(seconds: error.retryAfterSeconds ?? const Duration(days: 1).inSeconds));
  }
}
