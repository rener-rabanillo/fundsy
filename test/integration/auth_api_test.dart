// Runs against a live fundsy-api; skipped unless FUNDSY_API_URL and FUNDSY_API_LOG are set
// (see helpers/api_test_server.dart). Run the files one at a time: --concurrency=1.
import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/constants/api_constants.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/core/network/api_client.dart';
import 'package:fundsy/core/network/token_store.dart';
import 'package:fundsy/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:fundsy/features/auth/data/repositories/remote_auth_repository.dart';
import 'package:fundsy/features/auth/domain/entities/auth_entities.dart';
import 'package:fundsy/features/security/data/datasources/security_remote_datasource.dart';
import 'package:fundsy/features/security/domain/entities/access_log_entry.dart';

import '../helpers/test_database.dart';
import 'helpers/api_test_server.dart';

const _password = 'Fundsy#2026';
const _newPassword = 'Fundsy#2027!';

/// One device: its own token store, client, repositories and database.
class _Device {
  _Device() : tokens = MemoryTokenStore() {
    client = ApiClient(tokens, baseUrl: ApiTestServer.baseUrl!);
    auth = RemoteAuthRepository(
      AuthRemoteDatasource(client),
      tokens,
      database: openTestDatabase(),
      clearSettings: () async {},
    );
    security = ApiSecurityRemoteDatasource(client);
  }

  final MemoryTokenStore tokens;
  late final ApiClient client;
  late final RemoteAuthRepository auth;
  late final ApiSecurityRemoteDatasource security;

  void close() => client.close();
}

Matcher _authError(AppErrorCode code) => isA<AuthException>().having((error) => error.code, 'code', code);

/// Registers [email] and finishes the sign-up with the emailed code.
Future<AuthenticatedUser> _registerAndVerify(_Device device, String email, {String name = 'Ana Cruz'}) async {
  final challenge = await device.auth.signUp(preferredName: name, email: email, password: _password);
  final code = await ApiTestServer.latestCode(email, 'verify_email');
  return device.auth.verifyCode(challenge, code);
}

void main() {
  group('auth against fundsy-api', skip: ApiTestServer.skipReason, () {
    late _Device device;

    setUp(() async {
      await ApiTestServer.resetRateLimits();
      device = _Device();
    });
    tearDown(() => device.close());

    test('sign up → verify email → signed in with the server profile', () async {
      final email = ApiTestServer.uniqueEmail('signup');
      final challenge = await device.auth.signUp(preferredName: 'Ana Cruz', email: email, password: _password);

      expect(challenge.purpose, VerificationPurpose.verifyEmail);
      expect(challenge.resendAfter, const Duration(seconds: 60));
      expect(await device.auth.isSignedIn(), isFalse);

      // A wrong code is refused and the session doesn't start.
      final code = await ApiTestServer.latestCode(email, 'verify_email');
      final wrong = code == '000000' ? '111111' : '000000';
      await expectLater(device.auth.verifyCode(challenge, wrong), throwsA(_authError(AppErrorCode.invalidCode)));
      expect(await device.auth.isSignedIn(), isFalse);

      final user = await device.auth.verifyCode(challenge, code);
      expect(user.email, email);
      expect(user.name, 'Ana Cruz');
      expect(user.id, matches(RegExp(r'^[0-9a-f-]{36}$')));
      expect(user.profileVersion, greaterThanOrEqualTo(0));
      expect(await device.auth.isSignedIn(), isTrue);

      // Asking again within a minute is rate limited, with the wait.
      await expectLater(
        device.auth.resendCode(challenge),
        throwsA(
          isA<AuthException>()
              .having((error) => error.code, 'code', AppErrorCode.tooManyRequests)
              .having((error) => error.args['seconds'], 'seconds', isA<int>()),
        ),
      );

      // The verified email can't be registered again.
      await expectLater(
        _Device().auth.signUp(preferredName: 'Copy', email: email, password: _password),
        throwsA(anyOf(_authError(AppErrorCode.emailTaken), _authError(AppErrorCode.tooManyRequests))),
      );
    });

    test('log in, wrong password, and log in before verifying', () async {
      final email = ApiTestServer.uniqueEmail('login');
      await _registerAndVerify(device, email);
      await device.auth.logOut();
      expect(await device.auth.isSignedIn(), isFalse);

      await expectLater(
        device.auth.logIn(email: email, password: 'Wrong#2026'),
        throwsA(_authError(AppErrorCode.invalidCredentials)),
      );
      await expectLater(
        device.auth.logIn(email: ApiTestServer.uniqueEmail('nobody'), password: _password),
        throwsA(_authError(AppErrorCode.invalidCredentials)),
      );

      final result = await device.auth.logIn(email: email, password: _password);
      expect(result, isA<SignedIn>().having((signedIn) => signedIn.user.email, 'email', email));
      expect(await device.auth.isSignedIn(), isTrue);

      // A sign-up that was never verified: logging in leads to the code.
      final pending = ApiTestServer.uniqueEmail('pending');
      final other = _Device();
      addTearDown(other.close);
      await other.auth.signUp(preferredName: 'Pending', email: pending, password: _password);
      final unverified = await other.auth.logIn(email: pending, password: _password);
      expect(
        unverified,
        isA<VerificationRequired>().having(
          (required) => required.challenge.purpose,
          'purpose',
          VerificationPurpose.verifyEmail,
        ),
      );
      final code = await ApiTestServer.latestCode(pending, 'verify_email');
      final user = await other.auth.verifyCode((unverified as VerificationRequired).challenge, code);
      expect(user.email, pending);
    });

    test('an expired access token is refreshed once and the call retried', () async {
      await _registerAndVerify(device, ApiTestServer.uniqueEmail('refresh'));
      final before = (await device.tokens.read())!;
      await device.tokens.write(AuthTokens(accessToken: 'not-a-jwt', refreshToken: before.refreshToken));

      // Two calls at once share one refresh (the server accepts each refresh token once).
      final results = await Future.wait([device.security.isTwoFactorEnabled(), device.security.isTwoFactorEnabled()]);
      expect(results, [false, false]);

      final after = (await device.tokens.read())!;
      expect(after.refreshToken, isNot(before.refreshToken), reason: 'rotated');
      expect(after.accessToken, isNot('not-a-jwt'));
    });

    test('a refused refresh token ends the session', () async {
      await _registerAndVerify(device, ApiTestServer.uniqueEmail('expired'));
      final expired = expectLater(device.client.sessionExpired, emits(anything));
      await device.tokens.write(const AuthTokens(accessToken: 'not-a-jwt', refreshToken: 'revoked'));

      await expectLater(device.security.isTwoFactorEnabled(), throwsA(_authError(AppErrorCode.sessionExpired)));
      await expired;
      expect(await device.tokens.read(), isNull);
    });

    test('log out revokes the refresh token on the server', () async {
      await _registerAndVerify(device, ApiTestServer.uniqueEmail('logout'));
      final tokens = (await device.tokens.read())!;
      await device.auth.logOut();
      expect(await device.tokens.read(), isNull);

      // The old refresh token no longer works.
      final replay = _Device();
      addTearDown(replay.close);
      await replay.tokens.write(tokens);
      expect(await replay.client.refreshSession(), isNull);
    });

    test('two-factor: needs the password, then sign-in asks for an emailed code', () async {
      final email = ApiTestServer.uniqueEmail('2fa');
      await _registerAndVerify(device, email);

      await expectLater(
        device.security.setTwoFactorEnabled(true, currentPassword: 'Wrong#2026'),
        throwsA(_authError(AppErrorCode.incorrectPassword)),
      );
      await device.security.setTwoFactorEnabled(true, currentPassword: _password);
      expect(await device.security.isTwoFactorEnabled(), isTrue);

      final phone = _Device();
      addTearDown(phone.close);
      final result = await phone.auth.logIn(email: email, password: _password);
      expect(result, isA<VerificationRequired>());
      final challenge = (result as VerificationRequired).challenge;
      expect(challenge.purpose, VerificationPurpose.twoFactor);
      expect(await phone.auth.isSignedIn(), isFalse);

      final code = await ApiTestServer.latestCode(email, 'two_factor_authentication');
      final user = await phone.auth.verifyCode(challenge, code);
      expect(user.email, email);
      expect(await phone.auth.isSignedIn(), isTrue);

      await phone.security.setTwoFactorEnabled(false, currentPassword: _password);
      expect(await device.security.isTwoFactorEnabled(), isFalse);
    });

    test('change password: checks the current one; the new one signs in', () async {
      final email = ApiTestServer.uniqueEmail('password');
      await _registerAndVerify(device, email);

      await expectLater(
        device.security.changePassword(currentPassword: 'Wrong#2026', newPassword: _newPassword),
        throwsA(_authError(AppErrorCode.incorrectPassword)),
      );
      await expectLater(
        device.security.changePassword(currentPassword: _password, newPassword: 'weak'),
        throwsA(_authError(AppErrorCode.weakPassword)),
      );
      await device.security.changePassword(currentPassword: _password, newPassword: _newPassword);

      final other = _Device();
      addTearDown(other.close);
      await expectLater(
        other.auth.logIn(email: email, password: _password),
        throwsA(_authError(AppErrorCode.invalidCredentials)),
      );
      expect(await other.auth.logIn(email: email, password: _newPassword), isA<SignedIn>());
    });

    test('access logs record sign-ins, failed sign-ins, codes, syncs and sign-outs', () async {
      final email = ApiTestServer.uniqueEmail('logs');
      await _registerAndVerify(device, email);

      final other = _Device();
      addTearDown(other.close);
      await expectLater(
        other.auth.logIn(email: email, password: 'Wrong#2026'),
        throwsA(_authError(AppErrorCode.invalidCredentials)),
      );
      expect(await other.auth.logIn(email: email, password: _password), isA<SignedIn>());
      await other.client.get('/sync/changes', query: {'since': 0});
      await other.auth.logOut();

      // Syncs are recorded once the response is sent: give it a moment.
      var logs = <AccessLogEntry>[];
      for (var attempt = 0; attempt < 20; attempt++) {
        logs = await device.security.getAccessLogs();
        if (logs.any((entry) => entry.action == AccessAction.sync)) break;
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      final seen = [for (final entry in logs.reversed) '${entry.action.name}:${entry.status.name}'];
      // A failed sign-in is logged without being awaited (so timing reveals nothing), so it can land after the
      // next entry: compare without order.
      expect(
        seen,
        unorderedEquals(['logIn:success', 'logIn:failed', 'logIn:success', 'sync:success', 'logOut:success']),
      );
      expect(logs.every((entry) => entry.device?.startsWith(ApiConstants.userAgentProduct) ?? false), isTrue);

      // Paging: one at a time still returns everything, newest first.
      expect((await device.security.getAccessLogs(limit: 2)).map((entry) => entry.id), logs.take(2).map((e) => e.id));
    });

    test('two-factor sign-ins log the emailed code request', () async {
      final email = ApiTestServer.uniqueEmail('logs2fa');
      await _registerAndVerify(device, email);
      await device.security.setTwoFactorEnabled(true, currentPassword: _password);

      final other = _Device();
      addTearDown(other.close);
      expect(await other.auth.logIn(email: email, password: _password), isA<VerificationRequired>());

      final logs = await device.security.getAccessLogs();
      expect(logs.first.action, AccessAction.otpRequest);
    });

    test('active sessions: listed, another device signed out, this one refused', () async {
      final email = ApiTestServer.uniqueEmail('sessions');
      await _registerAndVerify(device, email);
      final other = _Device();
      addTearDown(other.close);
      await other.auth.logIn(email: email, password: _password);

      final sessions = await device.security.getActiveSessions();
      expect(sessions, hasLength(2));
      final current = sessions.singleWhere((session) => session.isCurrent);
      final remote = sessions.singleWhere((session) => !session.isCurrent);
      expect(remote.device, startsWith(ApiConstants.userAgentProduct));

      await expectLater(device.security.logOutSession(current.id), throwsA(isA<RuleViolationException>()));
      await device.security.logOutSession(remote.id);
      await expectLater(device.security.logOutSession(remote.id), throwsA(isA<RuleViolationException>()));

      expect(await device.security.getActiveSessions(), hasLength(1));
      // The other device can no longer refresh its session.
      expect(await other.client.refreshSession(), isNull);
      // This one still works.
      expect(await device.security.isTwoFactorEnabled(), isFalse);
    });

    test('delete account removes it on the server and signs out', () async {
      final email = ApiTestServer.uniqueEmail('delete');
      await _registerAndVerify(device, email);
      await expectLater(
        device.auth.deleteAccount(password: 'Wrong-password-1'),
        throwsA(_authError(AppErrorCode.incorrectPassword)),
      );
      expect(await device.auth.isSignedIn(), isTrue);
      await device.auth.deleteAccount(password: _password);
      expect(await device.auth.isSignedIn(), isFalse);

      await expectLater(
        _Device().auth.logIn(email: email, password: _password),
        throwsA(_authError(AppErrorCode.invalidCredentials)),
      );
    });

    test('an unreachable server is "unavailable", not a sign-in failure', () async {
      final offline = ApiClient(MemoryTokenStore(), baseUrl: 'http://127.0.0.1:9/api/v1');
      addTearDown(offline.close);
      final auth = RemoteAuthRepository(
        AuthRemoteDatasource(offline),
        MemoryTokenStore(),
        database: openTestDatabase(),
        clearSettings: () async {},
      );
      await expectLater(
        auth.logIn(email: 'a@example.test', password: _password),
        throwsA(isA<ServiceUnavailableException>()),
      );
    });
  });
}
