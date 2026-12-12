import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/features/chat/data/models/chat_message_model.dart';
import 'package:fundsy/features/chat/domain/entities/chat_message.dart';
import 'package:fundsy/features/chat/domain/entities/chat_usage.dart';

void main() {
  final now = DateTime(2026, 12, 12, 9, 5, 7);

  test('request lists the messages in order with the local time and language', () {
    final request = ChatMessageModel.request(
      [ChatMessage.user('  How am I doing?  ', sentAt: now), ChatMessage.assistant('Great.', sentAt: now)],
      now: now,
      languageCode: 'fil',
    );
    expect(request, {
      'messages': [
        {'role': 'user', 'content': 'How am I doing?'},
        {'role': 'assistant', 'content': 'Great.'},
      ],
      'now': '2026-12-12T09:05:07',
      'language': 'fil',
    });
  });

  test('request falls back to English for languages the server does not know', () {
    final request = ChatMessageModel.request(
      [ChatMessage.user('Hi', sentAt: now)],
      now: now,
      languageCode: 'es',
    );
    expect(request['language'], 'en');
  });

  test('replyText reads the assistant message', () {
    expect(
      ChatMessageModel.replyText({
        'message': {'role': 'assistant', 'content': ' I’m Fundsy. '},
      }),
      'I’m Fundsy.',
    );
  });

  test('replyText is null for a missing, blank or wrong message', () {
    expect(ChatMessageModel.replyText(const {}), isNull);
    expect(
      ChatMessageModel.replyText({
        'message': {'role': 'assistant', 'content': '  '},
      }),
      isNull,
    );
    expect(
      ChatMessageModel.replyText({
        'message': {'role': 'user', 'content': 'Hi'},
      }),
      isNull,
    );
  });

  test('usage reads the allowance, with the reset time in local time', () {
    expect(
      ChatMessageModel.usage({
        'usage': {
          'limit_tokens': 10000,
          'used_tokens': 12000,
          'remaining_tokens': 0,
          'resets_at': '2026-12-13T02:00:00.000Z',
        },
      }),
      ChatUsage(limitTokens: 10000, usedTokens: 12000, resetsAt: DateTime.utc(2026, 12, 13, 2).toLocal()),
    );
  });

  test('usage before the first message has no reset time', () {
    expect(
      ChatMessageModel.usage({
        'usage': {'limit_tokens': 10000, 'used_tokens': 0, 'remaining_tokens': 10000, 'resets_at': null},
      }),
      const ChatUsage(limitTokens: 10000, usedTokens: 0),
    );
  });

  test('usage is null when missing or malformed', () {
    expect(ChatMessageModel.usage(const {}), isNull);
    expect(
      ChatMessageModel.usage({
        'usage': {'limit_tokens': '10000', 'used_tokens': 0},
      }),
      isNull,
    );
  });
}
