// Runs against a live fundsy-api whose DeepSeek is a mock (DEEPSEEK_BASE_URL pointing at a stand-in that reads the
// TOTAL line and picks the first expense category); skipped unless FUNDSY_API_URL, FUNDSY_API_LOG and
// FUNDSY_API_AI_MOCK are set. Run the files one at a time: --concurrency=1.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/core/network/api_client.dart';
import 'package:fundsy/core/network/token_store.dart';
import 'package:fundsy/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:fundsy/features/auth/data/repositories/remote_auth_repository.dart';
import 'package:fundsy/features/receipts/data/datasources/receipt_remote_datasource.dart';
import 'package:fundsy/features/receipts/data/models/receipt_interpretation_model.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';

import '../helpers/fixtures.dart';
import '../helpers/test_database.dart';
import 'helpers/api_test_server.dart';

const _password = 'Fundsy#2026';

String? get _skipReason =>
    ApiTestServer.skipReason ??
    (Platform.environment['FUNDSY_API_AI_MOCK'] == null
        ? 'Set FUNDSY_API_AI_MOCK (the API must use the DeepSeek mock)'
        : null);

void main() {
  group('receipt interpretation against fundsy-api', skip: _skipReason, () {
    late MemoryTokenStore tokens;
    late ApiClient client;

    setUp(() async {
      await ApiTestServer.resetRateLimits();
      tokens = MemoryTokenStore();
      client = ApiClient(tokens, baseUrl: ApiTestServer.baseUrl!);
      final auth = RemoteAuthRepository(
        AuthRemoteDatasource(client),
        tokens,
        database: openTestDatabase(),
        clearSettings: () async {},
      );
      final email = ApiTestServer.uniqueEmail('receipt');
      final challenge = await auth.signUp(preferredName: 'Receipt Tester', email: email, password: _password);
      await auth.verifyCode(challenge, await ApiTestServer.latestCode(email, 'verify_email'));
    });

    tearDown(() => client.close());

    Map<String, Object?> request(String text) => ReceiptInterpretationModel.request(
      text: text,
      accounts: [wallet()],
      categories: [salary(), food()],
      now: DateTime(2026, 12, 12, 9),
      currencyCode: 'PHP',
      languageCode: 'en',
    );

    test('the receipt text comes back as a checked proposal the app reads', () async {
      final json = await ApiReceiptRemoteDatasource(client)
          .interpret(request('SM SUPERMARKET\n12/11/2026 12:48\nTOTAL 1,500.00\nCASH 2,000.00'));
      final receipt = ReceiptInterpretationModel.fromJson(json, currency);

      expect(receipt.type, TransactionType.outflow);
      expect(receipt.occurredAt, DateTime(2026, 12, 11, 12, 48));
      expect(receipt.amount, php(150000));
      expect(receipt.description, 'SM SUPERMARKET');
      expect(receipt.categoryId, foodId, reason: 'the expense category, not Salary');
      expect(receipt.accountId, isNull, reason: 'the server drops ids it didn’t offer');
    });

    test('an invalid request is refused before reaching the AI', () async {
      await expectLater(
        ApiReceiptRemoteDatasource(client).interpret({...request('x'), 'text': '   '}),
        throwsA(isA<RuleViolationException>()),
      );
    });

    test('signed out, the server refuses it', () async {
      await tokens.clear();
      await expectLater(
        ApiReceiptRemoteDatasource(client).interpret(request('TOTAL 1.00')),
        throwsA(isA<AppException>()),
      );
    });
  });
}
