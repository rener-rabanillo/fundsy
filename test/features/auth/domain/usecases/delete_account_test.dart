import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/features/auth/domain/repositories/auth_repository.dart';
import 'package:fundsy/features/auth/domain/usecases/delete_account.dart';

class _Repository implements AuthRepository {
  final passwords = <String>[];

  @override
  Future<void> deleteAccount({required String password}) async => passwords.add(password);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('sends the password to the repository', () async {
    final repository = _Repository();
    await DeleteAccount(repository)(password: 'Secret-pass-1');
    expect(repository.passwords, ['Secret-pass-1']);
  });

  test('an empty password is refused before anything is deleted', () async {
    final repository = _Repository();
    expect(() => DeleteAccount(repository)(password: ''), throwsArgumentError);
    expect(repository.passwords, isEmpty);
  });
}
