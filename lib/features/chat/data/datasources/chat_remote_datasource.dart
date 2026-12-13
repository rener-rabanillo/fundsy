import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/core/network/api_client.dart';
import 'package:fundsy/core/network/api_error_mapper.dart';
import 'package:fundsy/core/network/api_exception.dart';
import 'package:fundsy/features/chat/data/models/chat_message_model.dart';

/// The Fundsy server's assistant chat (it proxies the AI; the app never talks
/// to an AI provider directly).
abstract interface class ChatRemoteDatasource {
  /// Sends a request built by [ChatMessageModel.request] and returns the
  /// response's `data` (`message` and `usage`).
  Future<Map<String, Object?>> reply(Map<String, Object?> request);

  /// The response's `data` (`usage`).
  Future<Map<String, Object?>> usage();
}

/// `POST /ai/chat` and `GET /ai/chat/usage`. The server reads the signed-in
/// user's own data before answering, so a reply can take a while: it gets a
/// longer receive timeout than other calls. No AI configured, the AI
/// unreachable or an unusable answer (503/502) is
/// [ServiceUnavailableException]; a used-up daily allowance (429
/// `AI_QUOTA_EXCEEDED`) is [QuotaExceededException]; past 60 messages an hour,
/// 429 `TOO_MANY_REQUESTS`.
class ApiChatRemoteDatasource implements ChatRemoteDatasource {
  const ApiChatRemoteDatasource(this._client);

  final ApiClient _client;

  /// 90 s for the reply plus 90 s for a server waking from Render's free-plan sleep.
  static const Duration replyTimeout = Duration(seconds: 180);

  @override
  Future<Map<String, Object?>> reply(Map<String, Object?> request) async {
    try {
      final data = await _client.post('/ai/chat', body: request, receiveTimeout: replyTimeout);
      if (ChatMessageModel.replyText(data) == null) {
        throw const ApiException(code: ApiException.badResponse, message: 'The chat reply is missing.');
      }
      return data;
    } on ApiException catch (error) {
      throw ApiErrorMapper.toAppException(error);
    }
  }

  @override
  Future<Map<String, Object?>> usage() async {
    try {
      final data = await _client.get('/ai/chat/usage');
      if (ChatMessageModel.usage(data) == null) {
        throw const ApiException(code: ApiException.badResponse, message: 'The chat usage is missing.');
      }
      return data;
    } on ApiException catch (error) {
      throw ApiErrorMapper.toAppException(error);
    }
  }
}
