import 'package:fundsy/features/chat/domain/entities/chat_message.dart';
import 'package:fundsy/features/chat/domain/entities/chat_reply.dart';
import 'package:fundsy/features/chat/domain/entities/chat_usage.dart';

abstract interface class ChatRepository {
  /// Fundsy's reply to [conversation] (oldest first, ending with the user's
  /// message). The server reads the user's own financial data to answer.
  ///
  /// Throws `ServiceUnavailableException` when offline or when the server or
  /// its AI can't answer, `QuotaExceededException` once the daily allowance
  /// is used up, and `AuthException` (`tooManyRequests`) past the hourly
  /// message limit.
  Future<ChatReply> reply(List<ChatMessage> conversation, {required DateTime now, required String languageCode});

  /// The daily allowance used so far. Throws `ServiceUnavailableException`
  /// when offline or the server can't be reached.
  Future<ChatUsage> usage();
}
