import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fundsy/core/providers/api_providers.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:fundsy/features/auth/data/repositories/remote_auth_repository.dart';
import 'package:fundsy/features/auth/domain/entities/auth_entities.dart';
import 'package:fundsy/features/auth/domain/repositories/auth_repository.dart';
import 'package:fundsy/features/auth/domain/usecases/delete_account.dart';
import 'package:fundsy/features/auth/domain/usecases/log_in.dart';
import 'package:fundsy/features/auth/domain/usecases/log_out.dart';
import 'package:fundsy/features/auth/domain/usecases/sign_up.dart';
import 'package:fundsy/features/auth/domain/usecases/verify_code.dart';
import 'package:fundsy/features/profile/presentation/providers/profile_providers.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => RemoteAuthRepository(AuthRemoteDatasource(ref.watch(apiClientProvider)), ref.watch(tokenStoreProvider)),
);

/// Whether a session existed at launch. `main` overrides this after reading
/// the repository, so the router knows where to start before the first frame.
final initialSignedInProvider = Provider<bool>((ref) => false);

/// Whether the last session had expired at launch. `main` overrides this.
final initialSessionExpiredProvider = Provider<bool>((ref) => false);

/// True while the server has refused the session but the user stays in the
/// app with their local data: everything offline keeps working, nothing is
/// synced, and the AI screens ask them to log in again.
final sessionExpiredProvider = NotifierProvider<SessionExpiredController, bool>(SessionExpiredController.new);

class SessionExpiredController extends Notifier<bool> {
  @override
  bool build() => ref.read(initialSessionExpiredProvider);

  void _set(bool expired) => state = expired;
}

/// Whether the user is in the app (with a session, or with an expired one
/// they chose to keep using offline). The router listens to it to redirect
/// between the auth screens and the app.
final authControllerProvider = NotifierProvider<AuthController, bool>(AuthController.new);

class AuthController extends Notifier<bool> {
  @override
  bool build() {
    // The server refused the refresh token (signed out elsewhere, password
    // reset, 30 days without use): the user stays in the app with their local
    // data and is asked to log in again.
    final subscription = ref.read(apiClientProvider).sessionExpired.listen((_) {
      if (state) ref.read(sessionExpiredProvider.notifier)._set(true);
    });
    ref.onDispose(subscription.cancel);
    return ref.read(initialSignedInProvider);
  }

  /// The email of the account whose data is on this device, if any. Logging
  /// in to another account erases that data (see [_completeSignIn]).
  Future<String?> localAccountEmail() async {
    final email = (await ref.read(profileRepositoryProvider).getProfile())?.email.trim();
    return email == null || email.isEmpty ? null : email;
  }

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  /// Creates the account; the returned challenge is finished with [verifyCode].
  Future<VerificationChallenge> signUp({
    required String preferredName,
    required String email,
    required String password,
  }) => SignUp(_repository)(preferredName: preferredName, email: email, password: password);

  /// Signs in, or returns the challenge to finish with [verifyCode].
  Future<VerificationChallenge?> logIn({required String email, required String password}) async {
    switch (await LogIn(_repository)(email: email, password: password)) {
      case SignedIn(:final user):
        await _completeSignIn(user);
        return null;
      case VerificationRequired(:final challenge):
        return challenge;
    }
  }

  Future<void> verifyCode(VerificationChallenge challenge, String code) async =>
      _completeSignIn(await VerifyCode(_repository)(challenge, code));

  Future<VerificationChallenge> resendCode(VerificationChallenge challenge) => ResendCode(_repository)(challenge);

  Future<void> _completeSignIn(AuthenticatedUser user) async {
    final current = await ref.read(profileRepositoryProvider).getProfile();
    // Someone else's data is on this device: it must never be uploaded to
    // this account.
    if (current != null && current.id != user.id && current.email.toLowerCase() != user.email.toLowerCase()) {
      await _repository.eraseLocalData();
      ref.invalidate(appDatabaseProvider);
    }
    await ref
        .read(profileRepositoryProvider)
        .saveSignedIn(id: user.id, email: user.email, name: user.name, version: user.profileVersion);
    ref.invalidate(profileProvider);
    ref.read(sessionExpiredProvider.notifier)._set(false);
    state = true;
  }

  Future<void> logOut() async {
    await LogOut(_repository)();
    ref.read(sessionExpiredProvider.notifier)._set(false);
    state = false;
  }

  /// Deletes the account on the server and erases this device's data, then
  /// signs out. Every provider that read the old database is rebuilt.
  Future<void> deleteAccount() async {
    await DeleteAccount(_repository)();
    ref.invalidate(appDatabaseProvider);
    ref.read(sessionExpiredProvider.notifier)._set(false);
    state = false;
  }
}
