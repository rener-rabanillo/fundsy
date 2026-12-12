import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/features/auth/domain/entities/auth_entities.dart';
import 'package:fundsy/features/auth/domain/repositories/auth_repository.dart';
import 'package:fundsy/features/auth/domain/usecases/verify_code.dart';

class _Repository implements AuthRepository {
  String? verified;

  @override
  Future<AuthenticatedUser> verifyCode(VerificationChallenge challenge, String code) async {
    verified = code;
    return AuthenticatedUser(id: 'id', name: 'Ana', email: challenge.email);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const challenge = VerificationChallenge(email: 'ana@example.test', purpose: VerificationPurpose.verifyEmail);

  test('a 6-digit code (trimmed) reaches the repository', () async {
    final repository = _Repository();
    await VerifyCode(repository)(challenge, ' 012345 ');
    expect(repository.verified, '012345');
  });

  test('anything else is refused before calling the server', () async {
    final repository = _Repository();
    for (final code in ['', '12345', '1234567', '12a456']) {
      await expectLater(VerifyCode(repository)(challenge, code), throwsArgumentError);
    }
    expect(repository.verified, isNull);
  });
}
