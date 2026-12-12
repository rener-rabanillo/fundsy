import 'package:fundsy/features/chat/domain/entities/chat_message.dart';
import 'package:fundsy/features/chat/domain/entities/chat_usage.dart';

/// Fundsy's answer, with the chat allowance left after it.
class ChatReply {
  const ChatReply({required this.message, this.usage});

  final ChatMessage message;

  /// Null if the server didn't say.
  final ChatUsage? usage;
}
