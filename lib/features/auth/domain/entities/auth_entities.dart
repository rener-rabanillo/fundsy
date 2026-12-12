/// Why the server emailed a verification code.
enum VerificationPurpose {
  /// Finishing a sign-up (or a sign-in before the email was verified).
  verifyEmail('Verify email'),

  /// Two-factor sign-in.
  twoFactor('Two-factor sign-in');

  const VerificationPurpose(this.label);

  final String label;
}

/// A code was emailed to [email]; the sign-in finishes once it is entered.
final class VerificationChallenge {
  const VerificationChallenge({
    required this.email,
    required this.purpose,
    this.codeLifetime = const Duration(minutes: 5),
    this.resendAfter = const Duration(minutes: 1),
  });

  final String email;
  final VerificationPurpose purpose;

  /// How long the emailed code works.
  final Duration codeLifetime;

  /// How long to wait before asking for another code.
  final Duration resendAfter;
}

/// The account that just signed in, as the server knows it. Its [id] is
/// also the profile's id, so profile and preference changes sync to it.
final class AuthenticatedUser {
  const AuthenticatedUser({required this.id, required this.name, required this.email, this.profileVersion = 0});

  final String id;
  final String name;
  final String email;

  /// The server's version of the profile, so later name changes are based on it.
  final int profileVersion;
}

/// What a log in led to.
sealed class SignInResult {
  const SignInResult();
}

final class SignedIn extends SignInResult {
  const SignedIn(this.user);

  final AuthenticatedUser user;
}

/// The password was right, but a code must be entered first (two-factor, or
/// an email that was never verified).
final class VerificationRequired extends SignInResult {
  const VerificationRequired(this.challenge);

  final VerificationChallenge challenge;
}
