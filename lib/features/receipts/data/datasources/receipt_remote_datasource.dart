import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/core/network/api_client.dart';
import 'package:fundsy/core/network/api_error_mapper.dart';
import 'package:fundsy/core/network/api_exception.dart';

/// The Fundsy server's receipt interpretation (it proxies the AI, DeepSeek;
/// the app never talks to an AI provider directly).
abstract interface class ReceiptRemoteDatasource {
  /// Sends a request built by `ReceiptInterpretationModel.request` and returns
  /// the AI's answer as the JSON object `ReceiptInterpretationModel.fromJson`
  /// reads.
  Future<Map<String, Object?>> interpret(Map<String, Object?> request);
}

/// `POST /ai/receipts/interpret` → `data.receipt`. The server checks the AI's
/// answer (unknown ids, future dates and bad amounts come back as null).
/// No AI configured or reachable (503 `AI_UNAVAILABLE`) is
/// `receiptAiUnavailable`, an unusable answer (502 `AI_BAD_RESPONSE`)
/// `receiptUnreadable`; 30 scans an hour per user, then 429.
class ApiReceiptRemoteDatasource implements ReceiptRemoteDatasource {
  const ApiReceiptRemoteDatasource(this._client);

  final ApiClient _client;

  @override
  Future<Map<String, Object?>> interpret(Map<String, Object?> request) async {
    try {
      final data = await _client.post('/ai/receipts/interpret', body: request);
      final receipt = data['receipt'];
      if (receipt is! Map<String, Object?>) {
        throw const ApiException(code: ApiException.badResponse, message: 'The receipt answer is missing.');
      }
      return receipt;
    } on ApiException catch (error) {
      throw switch (error.code) {
        // DeepSeek answered with nothing usable, or the request was refused.
        'AI_BAD_RESPONSE' || 'INVALID_RECEIPT_REQUEST' => const RuleViolationException(
          'The receipt couldn’t be read.',
          code: AppErrorCode.receiptUnreadable,
        ),
        // The server is up, but its AI isn't (no key, DeepSeek down or out of balance).
        'AI_UNAVAILABLE' => const RuleViolationException(
          'Receipt reading isn’t available.',
          code: AppErrorCode.receiptAiUnavailable,
        ),
        _ => ApiErrorMapper.toAppException(error),
      };
    }
  }
}

/// For tests and builds without a server: every call fails with
/// [ServiceUnavailableException].
class UnconfiguredReceiptRemoteDatasource implements ReceiptRemoteDatasource {
  const UnconfiguredReceiptRemoteDatasource();

  @override
  Future<Map<String, Object?>> interpret(Map<String, Object?> request) async =>
      throw const ServiceUnavailableException('The Fundsy server isn’t available.');
}
