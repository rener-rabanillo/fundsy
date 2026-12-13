import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/core/network/api_error_mapper.dart';
import 'package:fundsy/core/network/api_exception.dart';
import 'package:fundsy/features/auth/domain/repositories/auth_repository.dart';
import 'package:fundsy/features/auth/domain/usecases/reset_password.dart';

class _Repository implements AuthRepository {
  final calls = <List<String>>[];

  @override
  Future<Duration> requestPasswordReset(String email) async {
    calls.add(['request', email]);
    return const Duration(seconds: 60);
  }

  @override
  Future<String> verifyPasswordResetCode(String email, String code) async {
    calls.add(['verify', email, code]);
    return 'token';
  }

  @override
  Future<void> resetPassword(String verificationToken, String newPassword) async {
    calls.add(['reset', verificationToken, newPassword]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Repository repository;

  setUp(() => repository = _Repository());

  group('RequestPasswordReset', () {
    test('sends the trimmed email and returns the resend wait', () async {
      expect(await RequestPasswordReset(repository)(' ana@example.test '), const Duration(seconds: 60));
      expect(repository.calls, [
        ['request', 'ana@example.test'],
      ]);
    });

    test('refuses an empty email', () async {
      await expectLater(RequestPasswordReset(repository)('  '), throwsArgumentError);
      expect(repository.calls, isEmpty);
    });
  });

  group('VerifyPasswordResetCode', () {
    test('a 6-digit code (trimmed) reaches the repository and returns the token', () async {
      expect(await VerifyPasswordResetCode(repository)('ana@example.test', ' 012345 '), 'token');
      expect(repository.calls, [
        ['verify', 'ana@example.test', '012345'],
      ]);
    });

    test('anything else is refused before calling the server', () async {
      for (final code in ['', '12345', '1234567', '12a456']) {
        await expectLater(VerifyPasswordResetCode(repository)('ana@example.test', code), throwsArgumentError);
      }
      expect(repository.calls, isEmpty);
    });
  });

  group('ResetPassword', () {
    test('sends the token and the password untouched', () async {
      await ResetPassword(repository)('token', ' NewPass1! ');
      expect(repository.calls, [
        ['reset', 'token', ' NewPass1! '],
      ]);
    });

    test('refuses an empty token or password', () async {
      await expectLater(ResetPassword(repository)('', 'NewPass1!'), throwsArgumentError);
      await expectLater(ResetPassword(repository)('token', ''), throwsArgumentError);
      expect(repository.calls, isEmpty);
    });
  });

  group('server errors', () {
    AppErrorCode? codeOf(String code) =>
        ApiErrorMapper.toAppException(ApiException(code: code, message: '', statusCode: 422)).code;

    test('SAME_PASSWORD and INVALID_VERIFICATION_TOKEN have their own codes', () {
      expect(codeOf('SAME_PASSWORD'), AppErrorCode.samePassword);
      expect(codeOf('INVALID_VERIFICATION_TOKEN'), AppErrorCode.resetExpired);
    });
  });
}
