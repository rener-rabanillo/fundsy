import 'package:fundsy/features/chat/domain/entities/chat_message.dart';
import 'package:fundsy/features/chat/domain/entities/chat_reply.dart';
import 'package:fundsy/features/chat/domain/repositories/chat_repository.dart';

/// Asks Fundsy to answer the last message of a conversation.
class SendChatMessage {
  const SendChatMessage(this._repository);

  final ChatRepository _repository;

  /// The longest message the server accepts.
  static const int maxLength = 2000;

  /// How many of the latest messages are sent, so follow-up questions keep
  /// their context while requests stay small.
  static const int historyLength = 20;

  /// [conversation] must end with a non-empty user message of at most
  /// [maxLength] characters, or this throws [ArgumentError].
  Future<ChatReply> call(List<ChatMessage> conversation, {required DateTime now, required String languageCode}) {
    if (conversation.isEmpty || !conversation.last.isUser) {
      throw ArgumentError.value(conversation, 'conversation', 'must end with a user message');
    }
    final text = conversation.last.content.trim();
    if (text.isEmpty || text.length > maxLength) {
      throw ArgumentError.value(text, 'message', 'must be 1 to $maxLength characters');
    }
    final recent = conversation.length > historyLength
        ? conversation.sublist(conversation.length - historyLength)
        : conversation;
    return _repository.reply(recent, now: now, languageCode: languageCode);
  }
}
