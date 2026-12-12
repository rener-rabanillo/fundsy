import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/features/chat/domain/entities/chat_message.dart';
import 'package:fundsy/features/chat/domain/entities/chat_usage.dart';

/// The JSON of `POST /ai/chat` and `GET /ai/chat/usage` (fundsy-api
/// `chat.service.js`).
abstract final class ChatMessageModel {
  /// `{ messages: [{ role, content }], now, language }`. `now` is the local
  /// wall-clock time (`YYYY-MM-DDTHH:MM:SS`), so "this month" is the user's.
  static Map<String, Object?> request(
    List<ChatMessage> conversation, {
    required DateTime now,
    required String languageCode,
  }) => {
    'messages': [
      for (final message in conversation) {'role': message.role.name, 'content': message.content.trim()},
    ],
    'now': DbCodecs.encodeLocalDateTime(now),
    'language': languageCode == 'fil' ? 'fil' : 'en',
  };

  /// `data.message.content`, or null when the answer has no usable text.
  static String? replyText(Map<String, Object?> data) => switch (data['message']) {
    {'role': 'assistant', 'content': final String content} when content.trim().isNotEmpty => content.trim(),
    _ => null,
  };

  /// `data.usage` = `{ limit_tokens, used_tokens, remaining_tokens, resets_at }`
  /// (`resets_at` UTC, null before the first message), or null when missing.
  static ChatUsage? usage(Map<String, Object?> data) => switch (data['usage']) {
    {'limit_tokens': final int limit, 'used_tokens': final int used} && final Map<String, Object?> usage => ChatUsage(
      limitTokens: limit,
      usedTokens: used,
      resetsAt: switch (usage['resets_at']) {
        final String text => DateTime.tryParse(text)?.toLocal(),
        _ => null,
      },
    ),
    _ => null,
  };
}
