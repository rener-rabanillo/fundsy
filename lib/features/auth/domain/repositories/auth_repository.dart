import 'package:fundsy/features/auth/domain/entities/auth_entities.dart';

/// Sign-up, sign-in and the session, kept by the Fundsy server. Failures are
/// `AuthException`s (wrong password, taken email, wrong code, rate limit…) or
/// `ServiceUnavailableException` when the server can't be reached.
abstract interface class AuthRepository {
  /// Whether this device holds a session.
  Future<bool> isSignedIn();

  /// Whether the server refused this device's last session (it wasn't ended
  /// with [logOut]). The user keeps using their local data meanwhile.
  Future<bool> isSessionExpired();

  /// Creates the account and emails a code that finishes it
  /// ([verifyCode] with [VerificationPurpose.verifyEmail]).
  Future<VerificationChallenge> signUp({
    required String preferredName,
    required String email,
    required String password,
  });

  Future<SignInResult> logIn({required String email, required String password});

  /// Checks an emailed code and, when it is right, starts the session.
  Future<AuthenticatedUser> verifyCode(VerificationChallenge challenge, String code);

  /// Emails a new code for the same purpose.
  Future<VerificationChallenge> resendCode(VerificationChallenge challenge);

  /// Ends the session on the server (best effort) and forgets it here.
  Future<void> logOut();

  /// Deletes the account on the server, then erases everything stored on
  /// this device. Needs a connection.
  Future<void> deleteAccount();

  /// Erases this device's data (database and settings) without touching the
  /// server, e.g. before another user signs in.
  Future<void> eraseLocalData();
}
